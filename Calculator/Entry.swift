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
    case AlgorithmError(String)
}

enum TokenType{
    case number
    case variable
    case function//(Int)
    case infix
    case postfix
    case lb, rb
    case comma
    
    
    static func map(_ str:String) throws -> Self{
        
        if try /(\+|\-|\*|\/|\%|\^)/.wholeMatch(in: str) != nil {
            return Self.infix
        }
        if try /[A-Z]+/.wholeMatch(in: str) != nil {
            return Self.variable
        }
        if try /\!/.wholeMatch(in: str) != nil {
            return Self.postfix
        }
        if try /[a-z]+/.wholeMatch(in: str) != nil {
            return Self.function(1)
        }
        if (str == "("){
            return Self.lb
        }
        if (str == ")"){
            return Self.rb
        }
        if nil != Double(str){
            return Self.number
        }
        throw CalError.NotAToken(str: "\(str) is not a token")
    }
}

enum Assoc { case left, right }

struct OpInfo {
    let precedence: Int
    let associativity: Assoc
    let isUnary: Bool
    let isPostfix: Bool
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
        if let _ = Double(token) {
            return Entry(str: token, type: .number)
        }
        switch token {
        case "+", "-", "*", "/", "^", "%":
            return Entry(str: token, type: .infix)
        case "(":
            return Entry(str: token, type: .lb)
        case ")":
            return Entry(str: token, type: .rb)
        case ",":
            return Entry(str: token, type: .comma)
        case "!":
            return Entry(str: token, type: .postfix)
        default:
            if try /[A-Z]+/.wholeMatch(in: token) != nil {
                return Entry(str: token, type: .variable)
            }
            
            
            if token == "dx" {
                return Entry(str: token, type: .function/*(2)*/) // exactly 2 args
            }
            
            if try /[a-z]+/.wholeMatch(in: token) != nil {
                return Entry(str: token, type: .function/*(1)*/)
            }
            throw CalError.NotAToken(str: "\(token) is not a token")
        }
        
    }
}
