import SwiftUI

struct LoginView: View {
    let onLoginSuccess: (String) -> Void
    
    @State private var username = ""
    @State private var password = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var theme: String = FlutterManager.shared.getTheme()
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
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
                
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Username")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        TextField("Enter username", text: $username)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .autocapitalization(.none)
                            .textContentType(.username)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        SecureField("Enter password", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                }
                .padding(.horizontal, 24)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Theme")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 16) {
                        ThemeButton(title: "Light", icon: "sun.max.fill", isSelected: theme == "light") {
                            theme = "light"
                            FlutterManager.shared.setTheme("light")
                        }
                        
                        ThemeButton(title: "Dark", icon: "moon.fill", isSelected: theme == "dark") {
                            theme = "dark"
                            FlutterManager.shared.setTheme("dark")
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Button(action: handleLogin) {
                    Text("Sign In")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValid ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
                .disabled(!isValid)
                .padding(.horizontal, 24)
                
                Spacer()
            }
            .navigationTitle("Login")
            .alert("Error", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
    }
    
    private var isValid: Bool {
        username.count >= 3 && password.count >= 3
    }
    
    private func handleLogin() {
        guard isValid else {
            errorMessage = "Username and password must be at least 3 characters"
            showError = true
            return
        }
        
        let uuid = UUID().uuidString
        FlutterManager.shared.setUuid(uuid)
        FlutterManager.shared.setTheme(theme)
        
        onLoginSuccess(uuid)
    }
}

struct ThemeButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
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
    LoginView { _ in }
}