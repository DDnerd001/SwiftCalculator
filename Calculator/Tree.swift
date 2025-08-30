//
//  Tree.swift
//  Calculator
//
//  Created by Mak Chun Hin on 29/08/2025.
//
import SwiftUI

struct ExprTreeView: View {
    var node: ExprNode?
    
    var body: some View {
        if let node = node {
            VStack(spacing: 16) {
                // Node value
                Text(node.val.str)
                    .font(.headline)
                    .padding(8)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(8)
                
                // Children (any number of arguments)
                if !node.nodes.isEmpty {
                    HStack(alignment: .top, spacing: 20) {
                        ForEach(Array(node.nodes.enumerated()), id: \.offset) { _, child in
                            ExprTreeView(node: child)
                        }
                    }
                }
            }
        } else {
            EmptyView()
        }
    }
}
