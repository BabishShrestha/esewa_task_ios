//
//  ContentView.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedItem: [String: Any]?
    @State private var showItemResult = false
    @State private var showFlutter = false
    @State private var userUuid: String = ""
    @State private var hasCheckedCachedLogin = false
    
    var body: some View {
        Group {
            if showFlutter {
                FlutterWrapperView(
                    userUuid: userUuid,
                    selectedItem: $selectedItem,
                    showItemResult: $showItemResult,
                    onDismiss: {
                        // When Flutter view dismisses (logout case)
                        print("📱 ContentView: Flutter view dismissed")
                        
                        // Verify cache is cleared
                        let cachedUuid = FlutterManager.shared.getCachedUserUuid()
                        if cachedUuid == nil {
                            print("✅ ContentView: Cache verified cleared")
                        } else {
                            print("⚠️ ContentView: WARNING - Cache still exists: \(cachedUuid!)")
                        }
                        
                        // Reset all state when going back to login
                        showFlutter = false
                        userUuid = ""
                        selectedItem = nil
                        showItemResult = false
                        
                        // Reset the cached login check flag so it can check again if needed
                        hasCheckedCachedLogin = false
                    }
                )
            } else {
                LoginView(
                    selectedItem: $selectedItem,
                    showItemResult: $showItemResult,
                    onLoginSuccess: { uuid in
                        userUuid = uuid
                        showFlutter = true
                    }
                )
            }
        }
        .onAppear {
            // Only check cached login once on initial app launch
            if !hasCheckedCachedLogin {
                checkCachedLogin()
                hasCheckedCachedLogin = true
            }
        }
        .sheet(isPresented: $showItemResult) {
            if let item = selectedItem {
                ItemResultView(selectedItem: item)
                    .onDisappear {
                        // When the item result sheet is dismissed, don't navigate anywhere
                        // This is the final screen - just clean up state
                        print("📱 ContentView: Item result sheet dismissed")
                        selectedItem = nil
                        showItemResult = false
                    }
            } else {
                // Fallback view if item is nil
                VStack {
                    Text("No item data available")
                        .padding()
                }
            }
        }
        // Observe an Equatable projection instead of the non-Equatable dictionary
        .onChange(of: selectedItem != nil) { hasValue in
            print("📱 ContentView: selectedItem changed: \(hasValue ? "has value" : "nil")")
            if let item = selectedItem {
                print("📱 ContentView: Item details: \(item)")
            }
        }
        .onChange(of: showItemResult) { newValue in
            print("📱 ContentView: showItemResult changed to: \(newValue)")
        }
    }
    
    private func checkCachedLogin() {
        // Ensure theme is loaded before checking login
        FlutterManager.shared.reloadThemeFromCache()
        
        // Only auto-login if we have a cached UUID
        if let cachedUuid = FlutterManager.shared.getCachedUserUuid(), !cachedUuid.isEmpty {
            userUuid = cachedUuid
            FlutterManager.shared.setUserInfo(uuid: cachedUuid)
            showFlutter = true
        }
    }
}

#Preview {
    ContentView()
}
