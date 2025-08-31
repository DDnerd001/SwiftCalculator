//
//  Opfunc.swift
//  Calculator
//
//  Created by Mak Chun Hin on 28/08/2025.
//
import Foundation



struct BiOp:OpInfo{
    let precedence: Int
    
    let associativity: Assoc
    
    let fun:Biop
    
    
    typealias Biop = (_ lhs:Double, _ rhs:Double)throws->Double
    
    static let dict:[String:BiOp] = [
        "+":Self.init(precedence: 1, associativity: .left, fun:{ lhs, rhs in
            return lhs+rhs
        }),
        "-":Self.init(precedence: 1, associativity: .left, fun:{ lhs, rhs in
            return lhs-rhs
        }),
        "*":Self.init(precedence: 2, associativity: .left, fun:{ lhs, rhs in
            return lhs*rhs
        }),
        "/":Self.init(precedence: 2, associativity: .left, fun:{ lhs, rhs in
            if rhs == 0{
                throw CalError.InvalidOperation("Division by zero")
            }
            return lhs/rhs
        }),
        "%":Self.init(precedence: 2, associativity: .left, fun:{ lhs, rhs in
            if rhs == 0{
                throw CalError.InvalidOperation("Division by zero")
            }
            return lhs.truncatingRemainder(dividingBy: rhs)
        }),
        "^":Self.init(precedence: 3, associativity: .right, fun:{ lhs, rhs in
            return pow(lhs,rhs)
        })
        
    ]
}

struct UniOp{
    
    enum type{
        case prefix, postfix
    }
    
    let t:type
    
    let fun:uniop
    
    
    typealias uniop = (_ value:Double)throws->Double
    
    static let dict:[String:Self] = [
        "!":Self.init(t: .postfix, fun: { val in
            var x:Int = 1
            if val<1{
                throw CalError.InvalidOperation("\(val) negative")
            }
            for i in 2...Int(val){
                x = x*i
            }
            return Double(x)
        })
    ]
}




struct MultiFunc{
    
    let arg:Int
    
    let fun:multifunc
    
    typealias multifunc = (_ vals:[Double])throws->Double
    
}


extension MultiFunc{
    
    static func sum(nums:[Double])->Double{
        return nums.reduce(into: 0) { partialResult, val in
            partialResult+=val
        }
    }
    
    static func mean(nums:[Double])->Double{
        let count = nums.count
        return sum(nums: nums)/Double(count)
    }
    
    static func variance(nums:[Double])->Double{
        let count = nums.count
        let mea = mean(nums: nums)
        return distSQ(nums: nums.map({ val in
            val - mea
        }))/Double(count)
    }
    
    static func distSQ(nums:[Double])->Double{
        return sum(nums: nums.map { val in
            val*val
        })
    }
    
    static func nCr(nums:[Double])->Double{
        if nums.count != 2{
            return -1
        }
        let n:Int = Int(nums[0])
        let k = Int(nums[1])
        
        if k==0 || k == n{
            return 1
        }
        var arr:[Int] = Array(repeating: 1, count: k+1)
        
        for i in 2...n {
            // Update array from right to left
            let start = min(i, k)
            let end = max(1, k + i - n)  // Ensure we don't go below 1
            for j in stride(from: start, through: end, by: -1) {
                arr[j] += arr[j - 1]
            }
        }
        
        return Double(arr[k])
    }
    
    static func nPr(nums:[Double])->Double{
        if nums.count != 2{
            return -1
        }
        
        let n = nums[0]
        let r = nums[1]
        var result = n
        for i in stride(from: n-1, to: n - r, by: -1) {
            result *= i
        }
        return result
    }
    
    // GCD for two integers
    static func gcd(_ a: Int, _ b: Int) -> Int {
        var a = abs(a)
        var b = abs(b)
        while b != 0 {
            let temp = b
            b = a % b
            a = temp
        }
        return a
    }

    // LCM for two integers
    static func lcm(_ a: Int, _ b: Int) -> Int {
        return abs(a * b) / gcd(a, b)
    }

    // GCD for a list of Doubles (treated as integers)
    static func gcd(list: [Double]) -> Double {
        guard let first = list.first else { return 0 }
        var result = Int(first)
        for num in list.dropFirst() {
            result = gcd(result, Int(num))
        }
        return Double(result)
    }

    // LCM for a list of Doubles (treated as integers)
    static func lcm(list: [Double]) -> Double {
        guard let first = list.first else { return 0 }
        var result = Int(first)
        for num in list.dropFirst() {
            result = lcm(result, Int(num))
        }
        return Double(result)
    }
    /*def binomial(n,k):
     if k==0 or k == n:
     return 1
     arr = [1]*(k+1)
     
     for i in range(2,n+1):
     for j in range(min(i,k)\
     ,max(-1,k+i-n-1)\
     ,-1):
     if j==0 or j == i:
     arr[j]=1
     else:
     arr [j] = arr[j]+arr[j-1]
     #print(f"at {i},{j}: {arr[j]}")
     
     return arr[j]*/
    
    
    static let dict:[String:Self] = [
        "max": Self.init(arg: .max, fun: { vals in
            vals.max()!
        }),
        "min": Self.init(arg: .max, fun: { vals in
            vals.min()!
        }),
        "dist": Self.init(arg: .max, fun: { vals in
            sqrt(distSQ(nums: vals))
        }),
        "distsq": Self.init(arg: .max, fun: distSQ),
        "mean": Self.init(arg: .max, fun: mean),
        "sum": Self.init(arg: .max, fun: sum),
        "variance": Self.init(arg: .max, fun: variance),
        "std": Self.init(arg: .max, fun: { vals in
            sqrt(variance(nums: vals))
        }),
        "lcm": Self.init(arg: .max, fun: lcm),
        "gcd": Self.init(arg: .max, fun: gcd),
        "ncr": Self.init(arg: 2, fun: nCr),
        "npr": Self.init(arg: 2, fun: nPr),
        "df": Self.init(arg: 2, fun: { vals in
            vals.max()!
        })
        
    ]
}

struct Unifunc{
    
    typealias UniOp = (_ val:Double)throws->Double
    
    static let dict:[String:UniOp] = [
        "sin": sin,
        "cos": cos,
        "tan": tan,
        "sinh": sinh,
        "cosh": cosh,
        "tanh": tanh,
        "arcsin": { val in
            if val > 1 || val < -1{
                throw CalError.InvalidOperation("\(val) out of range of arcsin:[-1,1]}")
            }
            return asin(val)
        },
        "arccos": { val in
            if val > 1 || val < -1{
                throw CalError.InvalidOperation("\(val) out of range of arccos:[-1,1]")
            }
            return acos(val)
        },
        "arctan": atan,
        "arcsinh": { val in
            return asinh(val)
        },
        "arccosh": { val in
            if val < 1{
                throw CalError.InvalidOperation("\(val) out of range of arccosh:[1,Inf)")
            }
            return acosh(val)
        },
        "arctanh": { val in
            if val > 1 || val < -1{
                throw CalError.InvalidOperation("\(val) out of range of arctanh:[-1,1]")
            }
            return atanh(val)
        },
        "round": round,
        "sqrt": { val in
            if val < 0{
                throw CalError.InvalidOperation("\(val) out of range of sqrt:[0,Inf)")
            }
            return val.squareRoot()
        },
        "log": { val in
            if val <= 0{
                throw CalError.InvalidOperation("\(val) out of range of log:(0,Inf)")
            }
            return log10(val)
        },
        "ln": { val in
            if val <= 0{
                throw CalError.InvalidOperation("\(val) out of range of log:(0,Inf)")
            }
            return log(val)
        },
        "exp": exp,
        "abs": abs,
        "floor": floor,
        "ceil": ceil,
        "sign": { val in
            if val == 0 {
                return 0
            }else if val.sign == .minus{
                return -1
            }else{
                return 1
            }
        },
        "e": { val in
            return pow(10, val)
        }
        
        
    ]
}


struct Memory{
    
    enum Content:CustomStringConvertible{
        
        case value(Double)
        case expression(String, ExprNode)
        
        func value(_ memory:Memory = Memory())throws->Double{
            switch self {
            case .value(let double):
                return double
            case .expression(let string, let exprNode):
                return try Calculator.output(node: exprNode, memory: memory)
            }
        }
        
        var expression:String?{
            switch self {
            case .value:
                return nil
            case .expression(let string, let exprNode):
                return string
            }
        }
        
        var node:ExprNode?{
            switch self {
            case .value:
                return nil
            case .expression(let string, let exprNode):
                return exprNode
            }
        }
        
        var description:String{
            switch self {
            case .value(let double):
                return double.description
            case .expression(let string, let exprNode):
                return string
            }
        }
    }
    
    
    var dict:[String:Content] = [
        "PI": .value(Double.pi),
        "E": .value(exp(1)),
        "ANS":.value(0)
        ,"REF":.expression("ANS", .init(val: .init(str: "ANS", type: .variable), childs: []))
    ]
    
    
}

extension Memory{
    
    func isReserved(_ key: String) -> Bool {
        return ["ANS", "PI", "E","RES"].contains(key)
    }
    
    mutating func addVal(key:String, val:Double){
        self.dict.updateValue(.value(val), forKey: key)
    }
    
    mutating func movVal(key:String, val:String)throws{
        if let res = self.dict[val]{
            self.dict.updateValue(res, forKey: key)
        }else{
            throw CalError.InvalidMemory(str:  "\(val) is not a valid key; Not uppercase")
        }
    }
    
    mutating func addKey(key:String)throws{
        if try /[A-Z]+/.wholeMatch(in: key) == nil{
            throw CalError.InvalidMemory(str: "\(key) is not a valid key; Not uppercase")
        }
        self.dict.updateValue(self.dict["ANS"]!, forKey: key)
    }
    
    mutating func addRef(expr:String, node:ExprNode)throws{
        var ex = expr
        if ex.contains("REF"){
            ex = ex.replacingOccurrences(of: "REF", with: "ANS")
        }
        var n2 = node
        ExprNode.apply(root: n2) { e in
            if e.val.str == "REF"{
                e.val = Entry.init(str: "ANS", type: .variable)
            }
        }
        
        self.dict.updateValue(.expression(ex, n2), forKey: "REF")
    }
    
    
}
