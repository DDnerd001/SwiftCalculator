import Cocoa
import Foundation
import Calculator

let x = "AA=".split(separator: "=")
print(x.count)
var value:Double
if let val = Double(x[1]){
    value = val
}
else {
        print("Invalid number: \(x[1])")
    }
let key = String(x[0])
print(value)
var cal = Calculator()
try cal.addMem(key: key, val: value)


//var greeting = "-36716 . 36763 -3.5 77+ 2*X - (-Y + 4.2exp(-3)/cos(THETA) + (A+B)*(C-. 5)^2 - 7Z9 + log(10) +sin(X+Y)*(X2+3.14)+eX"

var cal = Calculator()
let str = "-PI+55*.2"

cal.input(str: str)
do{
    try cal.parse()
}catch {
    print("Unexpected error: \(error).")
}
cal
//print(cal.printTree(cal.root))
