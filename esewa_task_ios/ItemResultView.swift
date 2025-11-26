//
//  ItemResultView.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import SwiftUI

struct ItemResultView: View {
    let selectedItem: [String: Any]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Success Icon
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.green)
                    .padding(.top, 40)
                
                Text("Item Selected")
                    .font(.title)
                    .fontWeight(.bold)
                
                // Item Details
                VStack(alignment: .leading, spacing: 16) {
                    if let title = selectedItem["title"] as? String {
                        DetailRow(label: "Title", value: title)
                    }
                    
                    if let price = selectedItem["price"] {
                        DetailRow(label: "Price", value: "$\(price)")
                    }
                    
                    if let id = selectedItem["id"] {
                        DetailRow(label: "ID", value: "\(id)")
                    }
                    
                    if let currency = selectedItem["currency"] as? String {
                        DetailRow(label: "Currency", value: currency)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal, 24)
                
                Spacer()
                
                // Action Button
                Button(action: {
                    dismiss()
                }) {
                    Text("Back to Login")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            .navigationTitle("Payment Result")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label + ":")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
    }
}

#Preview {
    ItemResultView(selectedItem: [
        "id": 1,
        "title": "Sample Product",
        "price": 99.99,
        "currency": "USD"
    ])
}

