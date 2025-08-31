//
//  Calculator.swift
//  Calculator
//
//  Created by Mak Chun Hin on 28/08/2025.
//


import RegexBuilder







struct Calculator{
    static let symOp = Array(BiOp.dict.keys.sorted())+Array(UniOp.dict.keys.sorted())
    
    var memory:Memory = Memory()
    
    var expression:String = ""
    
    var infix:Array<Entry> = []
    
    var postfix:Array<Entry> = []
    
    var root:ExprNode? = nil
    
    var result:Double = .nan
    
    mutating func clear(){
        self.expression = ""
        self.infix = []
        self.postfix = []
        self.root = nil
        self.result = .nan
    }
    
    mutating func addMem(key:String, val:Double)throws{
        if memory.isReserved(key){
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; \(key) is constant")
        }else if try /[A-Z]+/.wholeMatch(in: key) == nil{
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; Not uppercase")
        }else{
            self.memory.addVal(key: key, val: val)
        }
    }
    
    mutating func transfMem(key:String, val:String)throws{
        if memory.isReserved(key){
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; \(key) is constant")
        }else if try /[A-Z]+/.wholeMatch(in: key) == nil{
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; Not uppercase")
        }else if try /[A-Z]+/.wholeMatch(in: val) == nil{
            throw CalError.InvalidMemory(str: "\(val) is not a valid key; Not uppercase")
        }else{
            try self.memory.movVal(key: key, val: val)
        }
    }
    
    mutating func input(str:String){
        self.expression = str
    }
    
    func trim() throws -> String{
        if expression == ""{
            throw CalError.InvalidExpression(str: "Expression is empty")
        }
        var buffer = expression
        buffer.replace(/(\d+)(\s*)(\.)(\s*)(\d+)/) { match in
            "\(match.1)\(match.3)\(match.5)"
        }
        buffer.replace(/([^0-9])(\.)(\s*)(\d+)/) { match in
            "\(match.1)0\(match.2)\(match.4)"
        }
        
        buffer.replace(/(\d)(\s+)(\d)/) { match in
            "\(match.1)\(match.3)"
        }
        buffer.replace(/(\d)(\s+)(\d)/) { match in
            "\(match.1)\(match.3)"
        }
        buffer.replace(/(\d+)(\s*)([a-zA-Z]+)/) { match in
            "\(match.1)*\(match.3)"
        }
        buffer.replace(/([A-Z]+)(\s+)([A-Z]+)/) { match in
            "\(match.1)*\(match.3)"
        }
        buffer.replace(/([A-Z]+)(\s+)([A-Z]+)/) { match in
            "\(match.1)*\(match.3)"
        }
        buffer.replace(/\s+/) { match in
            ""
        }
        if buffer.first! == "-"{
            buffer = "0"+buffer
        }
        buffer.replace(/(\()(\-)/) { match in
            "\(match.1)0\(match.2)"
        }
        buffer.replace(/(\d|[A-Z])(\()/) { match in
            "\(match.1)*\(match.2)"
        }
        buffer.replace(/(\))(\d|[A-Z])/) { match in
            "\(match.1)*\(match.2)"
        }
        buffer.replace(/(\+|\-|\*|\/|\^|\%|\(|\)|[a-z]+|\,|\!)/) { match in
            " \(match.1) "
        }
        buffer.replace(/(\s+)/) { match in
            " "
        }
        return buffer
    }
    
    
    public mutating func parse() throws{//expression to infix
        //print("start")
        self.expression = try trim()
        //print(self.expression!)
        self.infix = try self.expression.split(separator: " ").map { str in
            try Entry.map(String(str))
        }
        /*print(self.infix.map({ e in
         "\(e.str):\(e.type),"
         }))*/
        try infixToPostfix()
        /*
        print(self.postfix.map({ e in
         "\(e.str)+\(e.type),"
         }))*/
        try self.toTree()
        print(self.printTree(self.root))
        self.result = try Self.output(node: root!, memory: memory)
        self.memory.addVal(key: "ANS", val: self.result)
        try self.memory.addRef(expr: self.expression, node: self.root!)
    }
    
    
    
    
    mutating func infixToPostfix() throws{
        var output: [Entry] = []
        var stack: [Entry] = []
        
        for token in self.infix {
            switch token.type {
                
                // Numbers and variables go straight to output
            case .number, .variable:
                output.append(token)
                
                // Functions go onto the stack
            case .function:
                stack.append(token)
                output.append(Entry.init(str: "sentinal", type: .comma))//use as sentinal...
                
                // Commas: pop until left parenthesis
            case .comma:
                while let top = stack.last {
                    if case .lb = top.type {
                        break
                    }
                    output.append(stack.removeLast())
                }
                
                // Infix operators
            case .infix:
                // pop while precedence/associativity rules hold
                while let top = stack.last {
                    if case .infix = top.type {
                        let op1 = BiOp.dict[token.str]!
                        let op2 = BiOp.dict[top.str]!
                        
                        if (op1.associativity == .left && op1.precedence <= op2.precedence) ||
                            (op1.associativity == .right && op1.precedence < op2.precedence) {
                            output.append(stack.removeLast())
                            continue
                        }
                    }
                    break
                }
                stack.append(token)
                
                // Prefix/postfix unary operators treated as functions
            case .postfix:
                output.append(token)
                
                // Left parenthesis
            case .lb:
                stack.append(token)
                
                // Right parenthesis: pop until left parenthesis
            case .rb:
                while let top = stack.last {
                    if case .lb = top.type {
                        stack.removeLast() // pop "("
                        break
                    } else {
                        output.append(stack.removeLast())
                    }
                }
                // if function is on top, pop it too
                if let top = stack.last, case .function = top.type {
                    output.append(stack.removeLast())
                }
            }
        }
        
        // Drain remaining stack
        while let top = stack.last {
            if case .lb = top.type {
                throw CalError.InvalidMemory(str: "Mismatched parentheses at end")
            }
            output.append(stack.removeLast())
        }
        
        self.postfix =  output
    }
    
    
    
    mutating func toTree() throws {
        var stack: [ExprNode] = []
        
        for token in self.postfix {
            /*
            print(stack.map({ e in
             printTree(e)
             }))
            print(token.str)*/
            switch token.type {
            case .number, .variable, .comma:
                // Leaf nodes
                stack.append(ExprNode(val: token, childs: []))
                
                /*
                 case .function(let n):
                 // Unary prefix function
                 var arr:[ExprNode] = []
                 
                 guard let arg = stack.popLast() else {
                 throw CalError.InvalidExpression(str: "Function \(token.str) wasn't associated with value")
                 }
                 stack.append(ExprNode(val: token, childs: [arg]))*/
                
            case .postfix:
                // Unary postfix function
                guard let arg = stack.popLast() else {
                    throw CalError.InvalidExpression(str: "Postfix \(token.str) wasn't associated with value")
                }
                stack.append(ExprNode(val: token, childs: [arg]))
                
            case .infix:
                // Binary operators
                guard let right = stack.popLast(), let left = stack.popLast() else {
                    throw CalError.InvalidExpression(str: "Infix \(token.str) wasn't associated with values")
                }
                stack.append(ExprNode(val: token, childs: [left, right]))
                
            case .function(let argCount):
                var args: [ExprNode] = []
                
                // Pop until sentinel comma
                while let last = stack.last, last.val.str != "sentinal" {
                    args.insert(stack.removeLast(), at: 0)
                }
                // Remove the sentinel
                if let last = stack.last, last.val.str == "sentinal" {
                    _ = stack.popLast()
                }
                
                // For fixed-arity functions, check argument count
                if argCount != .max && args.count != argCount {
                    throw CalError.InvalidExpression(str: "Function \(token.str) expects \(argCount) arguments, got \(args.count)")
                }
                
                stack.append(ExprNode(val: token, childs: args))
                
            case .lb, .rb:
                break // handled in infix → postfix
            }
        }
        
        guard let rootNode = stack.last else {
            throw CalError.InvalidExpression(str: "No expression tree created")
        }
        
        self.root = rootNode
    }
    
    
    
    func printTree(_ node: ExprNode?) -> String {
        guard let node = node else { return "" }
        var str = ""
        if !node.nodes.isEmpty{
            str = node.nodes.map({ e in
                printTree(e)
            }).joined(separator: ",")
        }
        return "\(node.val.str)(\(str))"
    }
    
    
    
    static func output(node:ExprNode, memory:Memory)throws -> Double{
        switch node.val.type {
        case .number:
            if let x = Double(node.val.str){
                return x
            }else{
                throw CalError.NotANumber(str: "\(node.val.str)")
            }
        case .variable:
            if let x = memory.dict[node.val.str]{
                return try x.value(memory)
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) not in memory")
            }
        case .function(let arg):
            if arg > 1{
                if let f = MultiFunc.dict[node.val.str]{
                    return try f.fun(node.nodes.map({ e in
                        try output(node: e, memory: memory)
                    }))
                }
            }
            if let f = Unifunc.dict[node.val.str]{
                if let arg = node.nodes.first{
                    return try f(try output(node: arg, memory: memory))
                }else{
                    throw CalError.InvalidExpression(str: "Input for \(node.val.str) is not found")
                }
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) is not a function")
            }
        case .infix:
            if let f = BiOp.dict[node.val.str]{
                if node.nodes.count == 2{
                    return try f.fun(try output(node: node.nodes[0], memory: memory), try output(node: node.nodes[1], memory: memory))
                }else{
                    throw CalError.InvalidExpression(str: "Inputs for \(node.val.str) are not found")
                }
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) is not a function")
            }
        case .postfix:
            if let f = UniOp.dict[node.val.str]{
                if let left = node.nodes.first{
                    return try f.fun(try output(node: left, memory: memory))
                }else{
                    throw CalError.InvalidExpression(str: "Input for \(node.val.str) is not found")
                }
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) is not a function")
            }
        case .lb:
            throw CalError.AlgorithmError("Not supposed")
        case .rb:
            throw CalError.AlgorithmError("Not supposed")
        case .comma:
            return 0
        }
    }
    
}





