//
//  PaymentDetailsView.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import SwiftUI

struct PaymentDetailsView: View {
    @State private var amount: String = ""
    @State private var description: String = ""
    @State private var merchantName: String = "eSewa Merchant"
    @State private var showFlutter: Bool = false
    @State private var userUuid: String = ""
    @State private var selectedItem: [String: Any]? = nil
    @State private var showItemResult: Bool = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Image(systemName: "creditcard.fill")
                        .resizable()
                        .frame(width: 60, height: 40)
                        .foregroundColor(.green)
                    
                    Text("Payment Details")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .padding(.top, 20)
                
                // Payment Form
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Merchant Name")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextField("Merchant Name", text: $merchantName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Amount")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextField("Enter amount", text: $amount)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.decimalPad)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $description)
                            .frame(minHeight: 80, maxHeight: 120)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .overlay(
                                Group {
                                    if description.isEmpty {
                                        Text("Payment description")
                                            .foregroundColor(Color.gray.opacity(0.5))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 8)
                                            .allowsHitTesting(false)
                                    }
                                },
                                alignment: .topLeading
                            )
                    }
                }
                .padding(.horizontal, 24)
                
                // Proceed to Flutter Button
                Button(action: navigateToFlutter) {
                    HStack {
                        Text("Proceed to Payment")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(isFormValid ? Color.green : Color.gray)
                    .cornerRadius(12)
                }
                .disabled(!isFormValid)
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .navigationTitle("Payment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        dismiss()
                    }
                }
            }
            .fullScreenCover(isPresented: $showFlutter) {
                FlutterWrapperView(
                    userUuid: userUuid,
                    selectedItem: $selectedItem,
                    showItemResult: $showItemResult
                )
            }
            .sheet(isPresented: $showItemResult) {
                if let item = selectedItem {
                    ItemResultView(selectedItem: item)
                }
            }
        }
    }
    
    private var isFormValid: Bool {
        !amount.isEmpty && !description.isEmpty && !merchantName.isEmpty
    }
    
    private func navigateToFlutter() {
        // Generate a user UUID if not already set
        if userUuid.isEmpty {
            userUuid = UUID().uuidString
        }
        
        // Set user info in FlutterManager
        FlutterManager.shared.setUserInfo(uuid: userUuid, appName: "eSewa Task")
        
        showFlutter = true
    }
}

// Payment data model
struct PaymentData {
    let amount: String
    let description: String
    let merchantName: String
}

#Preview {
    PaymentDetailsView()
}

