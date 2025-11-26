//
//  LoginView.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import SwiftUI

struct LoginView: View {
    @Binding var selectedItem: [String: Any]?
    @Binding var showItemResult: Bool
    
    @State private var username = ""
    @State private var password = ""
    @State private var showFlutter = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var userUuid = ""
    
    private enum Constants {
        static let minCredentialsLength = 3
        static let errorEmptyFields = "Please enter both username and password"
        static let errorInvalidCredentials = "Invalid credentials. Username and password must be at least \(minCredentialsLength) characters."
    }
    
    init(selectedItem: Binding<[String: Any]?> = .constant(nil), 
         showItemResult: Binding<Bool> = .constant(false)) {
        self._selectedItem = selectedItem
        self._showItemResult = showItemResult
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                headerView
                loginForm
                loginButton
                Spacer()
            }
            .navigationTitle("Login")
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .fullScreenCover(isPresented: $showFlutter) {
                FlutterWrapperView(
                    userUuid: userUuid,
                    selectedItem: $selectedItem,
                    showItemResult: $showItemResult
                )
            }
        }
    }
    
    // MARK: - View Components
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.circle.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.blue)
            
            Text("Welcome Back")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Sign in to continue")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.top, 40)
    }
    
    private var loginForm: some View {
        VStack(spacing: 16) {
            FormField(label: "Username", text: $username, isSecure: false)
            FormField(label: "Password", text: $password, isSecure: true)
        }
        .padding(.horizontal, 24)
    }
    
    private var loginButton: some View {
        Button(action: handleLogin) {
            Text("Sign In")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isFormValid ? Color.blue : Color.gray)
                .cornerRadius(12)
        }
        .disabled(!isFormValid)
        .padding(.horizontal, 24)
    }
    
    private var isFormValid: Bool {
        !username.isEmpty && !password.isEmpty
    }
    
    // MARK: - Actions
    
    private func handleLogin() {
        guard validateInput() else { return }
        
        userUuid = UUID().uuidString
        FlutterManager.shared.setUserInfo(uuid: userUuid)
        showFlutter = true
    }
    
    private func validateInput() -> Bool {
        guard !username.isEmpty, !password.isEmpty else {
            errorMessage = Constants.errorEmptyFields
            showError = true
            return false
        }
        
        guard username.count >= Constants.minCredentialsLength,
              password.count >= Constants.minCredentialsLength else {
            errorMessage = Constants.errorInvalidCredentials
            showError = true
            return false
        }
        
        return true
    }
}

// MARK: - FormField Component

private struct FormField: View {
    let label: String
    @Binding var text: String
    let isSecure: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            
            if isSecure {
                SecureField("Enter your \(label.lowercased())", text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            } else {
                TextField("Enter your \(label.lowercased())", text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
            }
        }
    }
}

#Preview {
    LoginView()
}
