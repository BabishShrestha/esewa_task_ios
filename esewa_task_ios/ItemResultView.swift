import SwiftUI

struct ItemResultView: View {
    let selectedItem: [String: Any]
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(Color.green.opacity(0.1))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "checkmark.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.green)
                    }
                    .padding(.top, 20)
                    
                    VStack(spacing: 8) {
                        Text("Payment Successful!")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Your order has been confirmed")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Divider()
                        .padding(.vertical, 8)
                    
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Order Details")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if let imageUrl = selectedItem["image_url"] as? String,
                           let url = URL(string: imageUrl) {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .empty:
                                    ProgressView()
                                        .frame(height: 200)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(height: 200)
                                        .cornerRadius(12)
                                case .failure:
                                    Image(systemName: "photo")
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(height: 200)
                                        .foregroundColor(.gray)
                                @unknown default:
                                    EmptyView()
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal)
                        }
                        
                        VStack(spacing: 16) {
                            DetailRow(
                                label: "Product",
                                value: selectedItem["title"] as? String ?? "Unknown",
                                icon: "tag.fill"
                            )
                            
                            Divider()
                            
                            DetailRow(
                                label: "Product ID",
                                value: "\(selectedItem["id"] as? Int ?? 0)",
                                icon: "number.circle.fill"
                            )
                            
                            Divider()
                            
                            DetailRow(
                                label: "Amount Paid",
                                value: formatPrice(
                                    price: selectedItem["price"] as? Int ?? 0,
                                    currency: selectedItem["currency"] as? String ?? "USD"
                                ),
                                icon: "dollarsign.circle.fill",
                                valueColor: .green
                            )
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "clock.fill")
                                    .foregroundColor(.blue)
                                Text("Transaction Date")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Text(formattedDate())
                                .font(.body)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .navigationTitle("Order Confirmed")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(true)
        }
    }
    
    private func formatPrice(price: Int, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        
        return formatter.string(from: NSNumber(value: price)) ?? "\(currency) \(price)"
    }
    
    private func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: Date())
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    let icon: String
    var valueColor: Color = .primary
    
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                    .frame(width: 24)
                Text(label)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(value)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(valueColor)
        }
    }
}

#Preview {
    ItemResultView(selectedItem: [
        "id": 1,
        "title": "Sample Product",
        "price": 99,
        "currency": "USD",
        "image_url": "https://i.imgur.com/placeholder.jpg"
    ])
}