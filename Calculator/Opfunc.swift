//
//  Opfunc.swift
//  Calculator
//
//  Created by Mak Chun Hin on 28/08/2025.
//
import Foundation

struct Bifunc{
    
    typealias BiOp = (_ lhs:Double, _ rhs:Double)->Double
    
    let dict:[String:BiOp] = [
        "+": { lhs, rhs in
            return lhs+rhs
        },
        "-": { lhs, rhs in
            return lhs-rhs
        },
        "*": { lhs, rhs in
            return lhs*rhs
        },
        "/": { lhs, rhs in
            return lhs/rhs
        },
        "%": { lhs, rhs in
            return lhs.truncatingRemainder( dividingBy: rhs)
        },
        "^": { lhs, rhs in
            return pow(lhs,rhs)
        }
    ]
}

struct Unifunc{
    
    typealias UniOp = (_ val:Double)->Double
    
    let dict:[String:UniOp] = [
        "SIN": { val in
            return sin(val)
        },
        "COS": { val in
            return cos(val)
        },
        "TAN": { val in
            return tan(val)
        },
        "SINH": { val in
            return sinh(val)
        },
        "COSH": { val in
            return cosh(val)
        },
        "TANH": { val in
            return tanh(val)
        },
        "ARCSIN": { val in
            return asin(val)
        },
        "ARCCOS": { val in
            return acos(val)
        },
        "ARCTAN": { val in
            return atan(val)
        },
        "ROUND": { val in
            return round(val)
        },
        "SQRT": { val in
            return val.squareRoot()
        },
        "LOG": { val in
            return log(val)
        },
        "!": { val in
            var x:Int = 1
            if val<1{
                return Double(x)
            }
            for i in 2...Int(val){
                x = x*i
            }
            return Double(x)
        }
        
        
    ]
}


struct Memory{
    
    var res:ExprNode? = nil
    
    var dict:[String:Double] = [
        "PI": Double.pi,
        "E":exp(1),
        "ANS":0
    ]
    
    func isReserved(_ key: String) -> Bool {
        return ["ANS", "PI", "E"].contains(key)
    }
    
    mutating func add(key:String, val:Double){
        self.dict.updateValue(val, forKey: key)
    }
}
