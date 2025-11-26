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
    let onLoginSuccess: (String) -> Void
    
    @State private var username = ""
    @State private var password = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var selectedTheme: String = "light"
    
    private enum Constants {
        static let minCredentialsLength = 3
        static let errorEmptyFields = "Please enter both username and password"
        static let errorInvalidCredentials = "Invalid credentials. Username and password must be at least \(minCredentialsLength) characters."
    }
    
    init(selectedItem: Binding<[String: Any]?> = .constant(nil), 
         showItemResult: Binding<Bool> = .constant(false),
         onLoginSuccess: @escaping (String) -> Void = { _ in }) {
        self._selectedItem = selectedItem
        self._showItemResult = showItemResult
        self.onLoginSuccess = onLoginSuccess
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                headerView
                loginForm
                themeSelector
                loginButton
                Spacer()
            }
            .navigationTitle("Login")
            .alert("Error", isPresented: $showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage)
            }
            .onAppear {
                // Reset state when view appears
                resetState()
            }
        }
    }
    
    // MARK: - State Management
    
    private func resetState() {
        // Reset form fields
        username = ""
        password = ""
        showError = false
        errorMessage = ""
        
        // Reload theme from cache
        selectedTheme = FlutterManager.shared.getThemeMode()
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
    
    private var themeSelector: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Theme")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 16) {
                ThemeOption(
                    title: "Light",
                    icon: "sun.max.fill",
                    isSelected: selectedTheme == "light"
                ) {
                    withAnimation {
                        selectedTheme = "light"
                    }
                    FlutterManager.shared.setThemeMode("light")
                }
                
                ThemeOption(
                    title: "Dark",
                    icon: "moon.fill",
                    isSelected: selectedTheme == "dark"
                ) {
                    withAnimation {
                        selectedTheme = "dark"
                    }
                    FlutterManager.shared.setThemeMode("dark")
                }
            }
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
        
        // Set theme and generate UUID synchronously for better performance
        FlutterManager.shared.setThemeMode(selectedTheme)
        let newUuid = UUID().uuidString
        FlutterManager.shared.setUserInfo(uuid: newUuid)
        
        // Notify parent view to show Flutter immediately
        onLoginSuccess(newUuid)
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
                    .submitLabel(.next)
            } else {
                TextField("Enter your \(label.lowercased())", text: $text)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .autocapitalization(.none)
                    .submitLabel(.next)
                    .textContentType(.username)
            }
        }
    }
}

// MARK: - ThemeOption Component

private struct ThemeOption: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? Color.blue : Color(.systemGray5))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(8)
        }
    }
}

#Preview {
    LoginView()
}
