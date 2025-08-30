import Cocoa
import Foundation
//import Calculator




var greeting = "3e10"

func trim(expression:String) -> String{
    if expression == ""{
        return ""
        //throw CalError.InvalidExpression(str: "Expression is empty")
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

print(trim(expression: greeting))
