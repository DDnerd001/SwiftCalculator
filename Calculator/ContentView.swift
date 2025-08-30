//
//  ContentView.swift
//  Calculator
//
//  Created by Mak Chun Hin on 28/08/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var calculator = Calculator()
    @State private var input: String = ""
    @State private var input2: String = ""
    @State private var errorMessage: String = ""
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            // Input expression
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
            
            Divider()
            HStack{
                VStack{
                    // Memory values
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
                                    Text("\(calculator.memory.dict[key]!)")
                                        .fontWeight(.bold)
                                }
                            }
                        }
                        .frame(height: 200)
                    }
                    .padding(.horizontal)
                    
                    Divider()
                    
                    // Functions list
                    VStack(alignment: .leading) {
                        Text("Functions")
                            .font(.headline)
                        
                        ScrollView {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: 16)]) {
                                ForEach(Array(calculator.uniop.dict.keys.sorted()), id: \.self) { fn in
                                    Button(fn) {
                                        if fn == "!"{
                                            inputAppend(fn)
                                        }else{
                                            inputAppend(fn+"(")
                                        }
                                    }
                                        .padding(6)
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(8)
                                }
                            }
                        }
                        .frame(height: 150)
                    }
                    .padding(.horizontal)
                }
                if let root = calculator.root {
                    VStack(alignment: .leading) {
                        Text("Expression Tree")
                            .font(.headline)
                        
                        ScrollView(.horizontal) {
                            ExprTreeView(node: root)
                                .padding()
                        }
                    }
                    .padding(.horizontal)
                }
            }
            Spacer()
        }
        
        
    }
    
    private func inputAppend(_ str:String){
        self.input.append(str)
    }
    
    
    private func add() {
        let x = input2.split(separator: "=")
        if x.count == 2{
            var value:Double=0
            if let val = Double(x[1]){
                value = val
            }
            else {
                print("Invalid number: \(x[1])")
            }
            let key = String(x[0])
            do {
                let key = String(x[0])
                try calculator.addMem(key: key, val: value)
            } catch {
                errorMessage = "\(error)"
            }
        }else{
            do {
                let key = String(x[0])
                try calculator.addMem(key: key, val: nil)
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
