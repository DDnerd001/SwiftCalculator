//
//  Monitor.swift
//  Calculator
//
//  Created by Mak Chun Hin on 31/08/2025.
//

import SwiftUI

struct KeypadView: View {
    
    @Binding var input: String
    
    var f1:()->()
    
    var f2:()->()
    
    
    let buttons: [[String]] = [
        ["(", ")", "C", "DEL"],
        ["!", "%", "^", "/"],
        ["7", "8", "9", "*"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        [".", "0", "ANS", "EXE"]
    ]
    
    
    func action(_ str:String){
        if str == "C"{
            f1()
        }
        else if str == "EXE"{
            f2()
        }
        else if str == "DEL"{
            if !input.isEmpty{
                input.removeLast()
            }
        }
        else{
            input.append(str+" ")
        }
    }
    
    
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(buttons, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { symbol in
                        Button(action: {
                            action(symbol)
                        }) {
                            Text(symbol)
                                .font(.system(size: 22, weight: .bold))
                                .frame(width: 50, height: 50)
                                .background(Color.gray.opacity(0.2))
                                .foregroundColor(.black)
                                .cornerRadius(12)
                        }
                    }
                }
            }
        }
        .padding()
    }
    
}

#Preview {
    //KeypadView(input: .constant(""))
}
