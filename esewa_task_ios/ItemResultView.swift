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
                
                // Item Image
                if let imageUrlString = selectedItem["image_url"] as? String,
                   let imageUrl = URL(string: imageUrlString) {
                    AsyncImage(url: imageUrl) { phase in
                        switch phase {
                        case .empty:
                            ProgressView()
                                .frame(width: 200, height: 200)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(maxWidth: 200, maxHeight: 200)
                                .cornerRadius(12)
                        case .failure:
                            Image(systemName: "photo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 200, height: 200)
                                .foregroundColor(.gray)
                        @unknown default:
                            EmptyView()
                        }
                    }
                    .padding(.bottom, 8)
                }
                
                // Item Details
                VStack(alignment: .leading, spacing: 16) {
                    if let title = selectedItem["title"] as? String {
                        DetailRow(label: "Title", value: title)
                    }
                    
                    if let priceRowText = formattedPriceText() {
                        DetailRow(label: "Price", value: priceRowText)
                    }
                    
                    if let id = selectedItem["id"] {
                        DetailRow(label: "ID", value: "\(id)")
                    }
                    
                    if let currency = selectedItem["currency"] as? String {
                        DetailRow(label: "Currency", value: currency)
                    }
                    
                    if let imageUrl = selectedItem["image_url"] as? String {
                        DetailRow(label: "Image URL", value: imageUrl)
                            .lineLimit(2)
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .navigationTitle("Payment Result")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(false)
        }
    }
    
    // MARK: - Helpers
    
    private func formattedPriceText() -> String? {
        guard let price = selectedItem["price"] else { return nil }
        
        let priceValue: String
        if let number = price as? NSNumber {
            priceValue = String(format: "%.2f", number.doubleValue)
        } else if let doubleVal = price as? Double {
            priceValue = String(format: "%.2f", doubleVal)
        } else if let intVal = price as? Int {
            priceValue = String(format: "%.2f", Double(intVal))
        } else {
            priceValue = "\(price)"
        }
        
        if let currency = selectedItem["currency"] as? String, !currency.isEmpty {
            return "\(currency) \(priceValue)"
        } else {
            return "$\(priceValue)"
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var lineLimit: Int? = nil
    
    var body: some View {
        HStack(alignment: .top) {
            Text(label + ":")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
                .lineLimit(lineLimit)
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
