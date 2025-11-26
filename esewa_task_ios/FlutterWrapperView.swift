//
//  FlutterWrapperView.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import SwiftUI
import Flutter

struct FlutterWrapperView: UIViewControllerRepresentable {
    @Environment(\.dismiss) var dismiss
    let userUuid: String
    @Binding var selectedItem: [String: Any]?
    @Binding var showItemResult: Bool
    var onDismiss: (() -> Void)?
    
    func makeCoordinator() -> CoordinatorWrapper {
        // SwiftUI will call this and manage the coordinator lifecycle
        return CoordinatorWrapper(
            selectedItem: $selectedItem,
            showItemResult: $showItemResult,
            onDismiss: onDismiss
        )
    }
    
    func makeUIViewController(context: Context) -> FlutterViewController {
        print("📱 FlutterWrapperView: Creating FlutterViewController with UUID: \(userUuid)")
        
        // CRITICAL: Explicitly reload theme from cache to ensure we have the latest value
        // This must happen BEFORE initializing Flutter engine
        FlutterManager.shared.reloadThemeFromCache()
        let currentTheme = FlutterManager.shared.getThemeMode()
        print("📱 FlutterWrapperView: Theme loaded from cache: \(currentTheme)")
        
        // CRITICAL: Set user info BEFORE initializing Flutter engine
        // Flutter's main() runs immediately when engine starts, so UUID must be set first
        if !userUuid.isEmpty {
            FlutterManager.shared.setUserInfo(uuid: userUuid)
            print("📱 FlutterWrapperView: UUID set before engine initialization")
        } else {
            print("⚠️ FlutterWrapperView: userUuid is empty!")
        }
        
        // Now initialize Flutter engine (this will trigger Flutter's main() which calls getConfig())
        FlutterManager.shared.initializeFlutter()
        
        // Verify theme is still correct after initialization
        let themeAfterInit = FlutterManager.shared.getThemeMode()
        print("📱 FlutterWrapperView: Theme after init: \(themeAfterInit)")
        
        // Set delegate using the coordinator from context (SwiftUI manages this)
        FlutterManager.shared.delegate = context.coordinator
        print("📱 FlutterWrapperView: Delegate set on FlutterManager")
        
        // Now create the view controller (method channel will be set up here)
        let controller = FlutterManager.shared.getFlutterViewController()
        
        print("📱 FlutterWrapperView: FlutterViewController created")
        return controller
    }
    
    func updateUIViewController(_ uiViewController: FlutterViewController, context: Context) {
        // Ensure delegate is always set (in case it was cleared)
        if FlutterManager.shared.delegate !== context.coordinator {
            FlutterManager.shared.delegate = context.coordinator
            print("📱 FlutterWrapperView: Updated delegate in updateUIViewController")
        }
    }
}

// Wrapper class to hold bindings and callbacks
final class CoordinatorWrapper: FlutterManagerDelegate {
    @Binding var selectedItem: [String: Any]?
    @Binding var showItemResult: Bool
    var onDismiss: (() -> Void)?
    
    init(selectedItem: Binding<[String: Any]?>, showItemResult: Binding<Bool>, onDismiss: (() -> Void)?) {
        self._selectedItem = selectedItem
        self._showItemResult = showItemResult
        self.onDismiss = onDismiss
    }
    
    func flutterDidLogout() {
        print("📱 CoordinatorWrapper: Logout callback triggered")
        
        // Clear all cached data
        FlutterManager.shared.clearAllCache()
        
        DispatchQueue.main.async { [weak self] in
            self?.onDismiss?()
        }
    }
    
    func flutterDidSelectItem(item: [String: Any]) {
        print("📱 CoordinatorWrapper: Item selected callback triggered with item: \(item)")
        print("📱 CoordinatorWrapper: Item details: \(item)")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                print("⚠️ CoordinatorWrapper: Self is nil in async block")
                return
            }
            
            // Set the selected item first
            self.selectedItem = item
            print("📱 CoordinatorWrapper: selectedItem set to: \(item)")
            
            // Show the result sheet first (while Flutter view is still visible)
            // This way the sheet appears on top of Flutter view
            self.showItemResult = true
            print("📱 CoordinatorWrapper: showItemResult set to true")
            
            // Then dismiss Flutter view after a brief delay to allow sheet to appear
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.onDismiss?()
            }
        }
    }
}
