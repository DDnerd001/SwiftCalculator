//
//  Entry.swift
//  Calculator
//
//  Created by Mak Chun Hin on 29/08/2025.
//
enum CalError:Error{
    case InvalidExpression(str:String)
    case NotAToken(str: String)
    case InvalidMemory(str:String)
    case InvalidFunction(str:String)
    case NotANumber(str:String)
    case InvalidOperation(String)
    case AlgorithmError(String)
}

enum TokenType:Equatable{
    case number
    case variable
    case function(Int)
    case infix
    case postfix
    case lb, rb
    case comma
    
    static func ==(lhs: TokenType, rhs: TokenType) -> Bool {
        switch (lhs, rhs) {
        case (.number, .number), (.variable, .variable),
            (.infix, .infix), (.postfix, .postfix),
            (.lb, .lb), (.rb, .rb), (.comma, .comma):
            return true
        case let (.function(a), .function(b)):
            return a == b
        default:
            return false
        }
    }
}

enum Assoc {
    case left
    case right
    case none   // for functions or prefix/postfix
}

protocol OpInfo {
    var precedence: Int {get}
    var associativity: Assoc {get}
}


struct Entry{
    var str:String
    
    var type:TokenType
    
    init(str: String, type: TokenType) {
        self.str = str
        self.type = type
    }
}



extension Entry {
    static func map(_ token: String) throws -> Entry {
        switch token {
        case "(":
            return Entry(str: token, type: .lb)
        case ")":
            return Entry(str: token, type: .rb)
        case ",":
            return Entry(str: token, type: .comma)
        default:
            if let _ = Double(token) {
                return Entry(str: token, type: .number)
            }
            if BiOp.dict.keys.contains(token){
                return Entry(str: token, type: .infix)
            }
            if let u = UniOp.dict[token] {
                let tt: TokenType = (u.t == .postfix) ? .postfix : .function(1)
                return Entry(str: token, type: tt)
            }
            
            if try /[A-Z]+/.wholeMatch(in: token) != nil {
                return Entry(str: token, type: .variable)
            }
            if let m = MultiFunc.dict[token] {
                return Entry(str: token, type: .function(m.arg))
            }
            if Unifunc.dict.keys.contains(token) {
                return Entry(str: token, type: .function(1))
            }
            throw CalError.NotAToken(str: "\(token) is not a token")
        }
        
    }
}


public class ExprNode {
    
    var val : Entry
    
    var nodes:[ExprNode]
    
    init(val: Entry, childs: [ExprNode]) {
        self.val = val
        self.nodes = childs
    }
    
    
}


extension ExprNode{
    
    static func apply(root:ExprNode, op:(ExprNode)->()){
        op(root)
        for node in root.nodes{
            apply(root: node, op: op)
        }
    }
}
