//
//  Calculator.swift
//  Calculator
//
//  Created by Mak Chun Hin on 28/08/2025.
//


import RegexBuilder




public class ExprNode {
    
    var val : Entry
    
    var left:ExprNode?
    var right:ExprNode?
    
    init(val: Entry, left: ExprNode?, right: ExprNode?) {
        self.val = val
        self.left = left
        self.right = right
    }
    
    
}


struct Calculator{
    
    var memory:Memory = Memory()
    
    let biop = Bifunc()
    
    let uniop = Unifunc()
    
    var expression:String? = nil
    
    var infix:Array<Entry> = []
    
    var postfix:Array<Entry> = []
    
    var root:ExprNode? = nil
    
    var result:Double = 0
    
    let operators: [String: OpInfo] = [
        "+": OpInfo(precedence: 2, associativity: .left, isUnary: false, isPostfix: false),
        "-": OpInfo(precedence: 2, associativity: .left, isUnary: false, isPostfix: false),
        "*": OpInfo(precedence: 3, associativity: .left, isUnary: false, isPostfix: false),
        "/": OpInfo(precedence: 3, associativity: .left, isUnary: false, isPostfix: false),
        "%": OpInfo(precedence: 3, associativity: .left, isUnary: false, isPostfix: false),
        "^": OpInfo(precedence: 4, associativity: .right, isUnary: false, isPostfix: false),
        "!": OpInfo(precedence: 5, associativity: .left, isUnary: true, isPostfix: true),
        // unary minus handled separately
    ]
    
    mutating func clear(){
        self.expression = nil
        self.infix = []
        self.postfix = []
        self.root = nil
        self.result = 0
    }
    
    mutating func addMem(key:String, val:Double?)throws{
        if memory.isReserved(key){
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; \(key) is constant")
        }else if val == nil{
            self.memory.add(key: key, val: self.memory.dict["ANS"]!)
        }else if try /[A-Z]+/.wholeMatch(in: key) == nil{
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; Not uppercase")
        }else{
            self.memory.add(key: key, val: val!)
        }
    }
    
    mutating func input(str:String){
        self.expression = str
    }
    
    func trim() throws -> String{
        if expression == nil || expression == ""{
            throw CalError.InvalidExpression(str: "Expression is empty")
        }
        var buffer = expression!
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
        buffer.replace(/(\d+)(\s*)([A-Z]+)/) { match in
            "\(match.1)*\(match.3)"
        }
        buffer.replace(/([A-Z]+)(\s*)(\d+)/) { match in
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
        buffer.replace(/(\+|\-|\*|\/|\^|\%|\(|\)|[a-z]+|\,)/) { match in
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
        self.infix = try self.expression!.split(separator: " ").map { str in
            Entry(str: String(str), type: try .map(String(str)))
        }
        /*print(self.infix.map({ e in
         "\(e.str):\(e.type),"
         }))*/
        infixToPostfix()
        /*print(self.postfix.map({ e in
         "\(e.str)+\(e.type),"
         }))*/
        try self.toTree()
        //print(self.printTree(self.root))
        self.result = try self.output(node: root!)
        self.memory.add(key: "ANS", val: self.result)
    }
    
    
    
    
    mutating func infixToPostfix() {
        var output: [Entry] = []
        var stack: [Entry] = []
        
        for token in self.infix {
            switch token.type {
            case .number, .variable:
                output.append(token)
                
            case .function:
                stack.append(token)
                
            case .postfix:
                output.append(token)
                
            case .infix:
                loop: while let top = stack.last {
                    switch top.type {
                    case .infix:
                        if let topInfo = operators[top.str],
                           let curInfo = operators[token.str] {
                            if (topInfo.precedence > curInfo.precedence) ||
                                (topInfo.precedence == curInfo.precedence && curInfo.associativity == .left) {
                                output.append(stack.removeLast())
                            } else {
                                break loop
                            }
                        } else { break loop }
                    case .function:
                        output.append(stack.removeLast())
                    default:
                        break loop   // 👈 must break the while, not just switch
                    }
                }
                stack.append(token)
                
                
                
            case .lb:
                stack.append(token)
            case .rb:
                while let top = stack.last, top.str != "(" {
                    output.append(stack.removeLast())
                }
                _ = stack.popLast() // remove "("
                if let top = stack.last, top.type == .function {
                    output.append(stack.removeLast())
                }
                
            case .comma:
                break
            }
        }
        
        while let top = stack.popLast() {
            output.append(top)
        }
        
        self.postfix =  output
    }
    
    
    
    mutating func toTree() throws  {
        var stack: [ExprNode] = []
        
        for token in self.postfix  {
            switch token.type {
            case .number:
                stack.append(.init(val: token, left: nil, right: nil))
                
                
            case .variable:
                stack.append(.init(val: token, left: nil, right: nil))
                
            case .function:
                if let arg = stack.popLast() {
                    stack.append(.init(val: token, left: arg, right: nil))
                } else {
                    throw CalError.InvalidExpression(str: "Function \(token.str) wasn't associated with value")
                }
                
            case .postfix:
                if let child = stack.popLast() {
                    stack.append(.init(val: token, left: child, right: nil))
                } else {
                    throw CalError.InvalidExpression(str: "Postfix \(token.str) wasn't associated with value")
                }
                
            case .infix:
                guard let right = stack.popLast(), let left = stack.popLast() else {
                    throw CalError.InvalidExpression(str: "Infix \(token.str) wasn't associated with values")
                }
                stack.append(.init(val: token, left: left, right: right))
                /*
                if let right = stack.popLast(), let left = stack.popLast() {
                    stack.append(.init(val: token, left: left, right: right))
                } else {
                    throw CalError.InvalidExpression(str: "Infix \(token.str) wasn't associated with values")
                }*/
                
                
                
            case .lb, .rb:
                break // Parentheses are handled in infix → postfix
            case .comma:
                break
            }
        }
        
        self.root = stack.last
    }
    
    
    func printTree(_ node: ExprNode?) -> String {
        guard let node = node else { return "" }
        return "(\(printTree(node.left)) \(node.val.str) \(printTree(node.right)))"
    }
    
    
    
    func output(node:ExprNode)throws -> Double{
        switch node.val.type {
        case .number:
            if let x = Double(node.val.str){
                return x
            }else{
                throw CalError.NotANumber(str: "\(node.val.str)")
            }
        case .variable:
            if let x = self.memory.dict[node.val.str]{
                return x
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) not in memory")
            }
        case .function:
            if let f = self.uniop.dict[node.val.str]{
                if let left = node.left{
                    return f(try output(node: left))
                }else{
                    throw CalError.InvalidExpression(str: "Input for \(node.val.str) is not found")
                }
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) is not a function")
            }
        case .infix:
            if let f = self.biop.dict[node.val.str]{
                if let left = node.left, let right = node.right{
                    return f(try output(node: left), try output(node: right))
                }else{
                    throw CalError.InvalidExpression(str: "Inputs for \(node.val.str) are not found")
                }
            }else{
                throw CalError.InvalidMemory(str: "\(node.val.str) is not a function")
            }
        case .postfix:
            if let f = self.uniop.dict[node.val.str]{
                if let left = node.left{
                    return f(try output(node: left))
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





