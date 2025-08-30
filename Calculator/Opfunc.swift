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
        "sin": { val in
            return sin(val)
        },
        "cos": { val in
            return cos(val)
        },
        "tan": { val in
            return tan(val)
        },
        "sinh": { val in
            return sinh(val)
        },
        "cosh": { val in
            return cosh(val)
        },
        "tanh": { val in
            return tanh(val)
        },
        "arcsin": { val in
            return asin(val)
        },
        "arccos": { val in
            return acos(val)
        },
        "arctan": { val in
            return atan(val)
        },
        "round": { val in
            return round(val)
        },
        "sqrt": { val in
            return val.squareRoot()
        },
        "log": { val in
            return log10(val)
        },
        "ln": { val in
            return log(val)
        },
        "exp": { val in
            return exp(val)
        },
        "abs": { val in
            return abs(val)
        },
        "floor": { val in
            return floor(val)
        },
        "ceil": { val in
            return ceil(val)
        },
        "e": { val in
            return pow(10, val)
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
