//
//  ContentView.swift
//  Calculator
//
//  Created by Mak Chun Hin on 28/08/2025.
//

import SwiftUI
import CalculatorAPI

struct ContentView: View {
    @State private var calculator = Calculator()
    @State private var input: String = ""
    @State private var input2: String = ""
    @State private var errorMessage: String = ""
    
    
    func clear(){
        calculator.clear()
        input = ""
        input2 = ""
        errorMessage = ""
    }
    
    
    var body: some View {
        HStack{
            VStack(alignment: .leading, spacing: 16) {
                
                // Input expression
                self.displayMonitor
                
                Divider()
                HStack{
                    KeypadView(input: $input, f1: clear, f2:evaluate)
                        .frame(width: 320, height: 400)
                        .fixedSize()
                    VStack{
                        // Memory values
                        self.memory
                        // Functions list
                        self.functions
                    }
                    .frame(width: 350, height: 400)
                    .fixedSize()
                    
                }
                Spacer()
            }
            
            if calculator.root != nil {
                Divider()
                self.tree
            }
        }
        
    }
    
    @ViewBuilder var displayMonitor:some View{
        
        HStack {
            TextField("Enter expression", text: $input)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Button("Evaluate") {
                evaluate()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal)
        // Parsed expression
        if !calculator.expression.isEmpty {
            Text("Parsed: \(calculator.expression)")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal)
        }
        
        // Result or error
        if !calculator.result.isNaN {
            Text("Result: \(String(calculator.result))")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.blue)
                .padding(.horizontal)
        }
        if !errorMessage.isEmpty {
            Text("Error: \(errorMessage)")
                .foregroundColor(.red)
                .padding(.horizontal)
        }
    }
    
    
    var memory:some View{
        VStack(alignment: .leading) {
            HStack {
                Text("Memory")
                    .font(.headline)
                Spacer()
                Button("Clear") {
                    calculator.memory = Memory() // reset to PI, E, ANS
                }
                .foregroundColor(.red)
            }
            
            List {
                HStack {
                    TextField("Key:Value", text: $input2)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Add") {
                        add()
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(.horizontal)
                ForEach(Array(calculator.memory.dict.keys.sorted()), id: \.self) { key in
                    HStack {
                        Button(key) {
                            inputAppend(key)
                        }
                        .fontWeight(.bold)
                        Spacer()
                        Text("\(calculator.memory.dict[key]!.description)")
                            .fontWeight(.bold)
                    }
                }
            }
            .frame(height: 200)
        }
        .padding(.horizontal)
    }
    
    var functions: some View {
        VStack(alignment: .leading) {
            Text("Functions")
                .font(.headline)
            
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 16)]) {
                    let keys = Array(BiOp.dict.keys.sorted())+Array(UniOp.dict.keys.sorted())
                    
                    ForEach(keys, id: \.self) { fn in
                        FunctionButton(fn: fn, input: self.$input)
                    }
                }
                Divider()
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 16)]) {
                    let keys = Array(Unifunc.dict.keys.sorted())
                    
                    ForEach(keys, id: \.self) { fn in
                        FunctionButton(fn: fn, input: self.$input)
                    }
                }
                Divider()
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 16)]) {
                    let keys = Array(MultiFunc.dict.keys.sorted())
                    
                    ForEach(keys, id: \.self) { fn in
                        FunctionButton(fn: fn, input: self.$input)
                    }
                }
            }
            .frame(height: 150)
        }
        .padding(.horizontal)
    }
    
    
    var tree:some View{
        VStack(alignment: .center) {
            Text("Expression Tree")
                .font(.headline)
            
            ScrollView(.horizontal) {
                ExprTreeView(node: calculator.root)
                    .padding()
            }
        }
        .padding(.horizontal)
    }
    
    private func inputAppend(_ str:String){
        self.input.append(str)
    }
    
    
    private func add() {
        let x = input2.split(separator: "=")
        if x.count == 2{
            if let val = Double(x[1]){
                do {
                    let key = String(x[0])
                    try calculator.addMem(key: key, val: val)
                } catch {
                    errorMessage = "\(error)"
                }
            }else{
                do {
                    let key = String(x[0])
                    try calculator.transfMem(key: key, val: String(x[1]))
                } catch {
                    errorMessage = "\(error)"
                }
            }
        }else{
            do {
                let key = String(x[0])
                try calculator.memory.addKey(key: key)
            } catch {
                errorMessage = "\(error)"
            }
        }
    }
    
    private func evaluate() {
        calculator.clear()
        calculator.input(str: input)
        do {
            try calculator.parse()
            errorMessage = ""
        } catch {
            calculator.clear()
            errorMessage = "\(error)"
        }
    }
}


#Preview {
    ContentView()
}
