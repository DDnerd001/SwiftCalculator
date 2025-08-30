//
//  FuncButton.swift
//  Calculator
//
//  Created by Mak Chun Hin on 30/08/2025.
//
import SwiftUI

struct FunctionButton: View {
    let fn: String
    @Binding var input: String // bind to your actual input if needed
    
    var body: some View {
        Button(action: {
            if Calculator.symOp.contains(fn) {
                input.append(fn)
            } else {
                input.append(fn + "(")
            }
        }) {
            Text(fn)
                .frame(maxWidth: .infinity)
        }
        .padding(6)
        .background(Color.gray.opacity(0.2))
        .cornerRadius(8)
    }
}
