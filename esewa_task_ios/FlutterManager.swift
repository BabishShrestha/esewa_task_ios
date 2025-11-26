//
//  FlutterManager.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import Foundation
import Flutter
import FlutterPluginRegistrant
import UIKit

protocol FlutterManagerDelegate: AnyObject {
    func flutterDidLogout()
    func flutterDidSelectItem(item: [String: Any])
}

final class FlutterManager {
    static let shared = FlutterManager()
    
    private enum Constants {
        static let methodChannelName = "com.esewa.task/native_bridge"
        static let engineName = "esewa_task_engine"
        static let defaultAppName = "eSewa Task"
        static let userUuidKey = "com.esewa.task.user_uuid"
        static let themeModeKey = "com.esewa.task.theme_mode"
    }
    
    private var flutterEngine: FlutterEngine?
    weak var delegate: FlutterManagerDelegate?
    
    private var currentUserUuid: String?
    private var currentAppName: String = Constants.defaultAppName
    private var currentThemeMode: String = "light"
    
    private init() {
        // Load cached UUID on initialization
        loadCachedUserUuid()
        // Load cached theme or detect system theme
        loadCachedThemeMode()
    }
    
    // MARK: - Theme Management
    
    private func updateThemeMode() {
        if #available(iOS 13.0, *) {
            let userInterfaceStyle = UITraitCollection.current.userInterfaceStyle
            currentThemeMode = userInterfaceStyle == .dark ? "dark" : "light"
        } else {
            currentThemeMode = "light"
        }
        print("📱 FlutterManager: Theme mode set to: \(currentThemeMode)")
    }
    
    private func loadCachedThemeMode() {
        if let cachedTheme = UserDefaults.standard.string(forKey: Constants.themeModeKey),
           cachedTheme == "light" || cachedTheme == "dark" {
            currentThemeMode = cachedTheme
            print("📱 FlutterManager: Loaded cached theme: \(cachedTheme)")
        } else {
            // No cached theme, detect from system
            updateThemeMode()
        }
    }
    
    private func saveThemeMode(_ theme: String) {
        UserDefaults.standard.set(theme, forKey: Constants.themeModeKey)
        print("📱 FlutterManager: Saved theme to cache: \(theme)")
    }
    
    func setThemeMode(_ theme: String) {
        guard theme == "light" || theme == "dark" else { return }
        currentThemeMode = theme
        saveThemeMode(theme)
        print("📱 FlutterManager: Theme mode updated to: \(theme)")
    }
    
    func getThemeMode() -> String {
        return currentThemeMode
    }
    
    func reloadThemeFromCache() {
        // Force reload theme from UserDefaults to ensure we have the latest value
        if let cachedTheme = UserDefaults.standard.string(forKey: Constants.themeModeKey),
           cachedTheme == "light" || cachedTheme == "dark" {
            currentThemeMode = cachedTheme
            print("📱 FlutterManager: Reloaded theme from cache: \(cachedTheme)")
        } else {
            // No cached theme, use system default
            updateThemeMode()
            print("📱 FlutterManager: No cached theme, using system default: \(currentThemeMode)")
        }
    }
    
    // MARK: - UUID Persistence
    
    private func loadCachedUserUuid() {
        if let cachedUuid = UserDefaults.standard.string(forKey: Constants.userUuidKey), !cachedUuid.isEmpty {
            currentUserUuid = cachedUuid
            print("📱 FlutterManager: Loaded cached UUID: \(cachedUuid)")
        }
    }
    
    private func saveUserUuid(_ uuid: String) {
        UserDefaults.standard.set(uuid, forKey: Constants.userUuidKey)
        print("📱 FlutterManager: Saved UUID to cache: \(uuid)")
    }
    
    func clearUserUuid() {
        currentUserUuid = nil
        UserDefaults.standard.removeObject(forKey: Constants.userUuidKey)
        
        // Verify the cache was cleared
        let verifyCleared = UserDefaults.standard.string(forKey: Constants.userUuidKey)
        if verifyCleared == nil {
            print("✅ FlutterManager: UUID cache successfully cleared")
        } else {
            print("⚠️ FlutterManager: WARNING - UUID cache still exists after clear!")
        }
    }
    
    func clearAllCache() {
        // Clear UUID
        clearUserUuid()
        
        // Note: We keep theme preference on logout, but if you want to clear it too:
        // UserDefaults.standard.removeObject(forKey: Constants.themeModeKey)
        
        // Force UserDefaults to synchronize
        UserDefaults.standard.synchronize()
        print("📱 FlutterManager: All cache cleared and synchronized")
    }
    
    func getCachedUserUuid() -> String? {
        // Always check UserDefaults directly to get the actual cached value
        // The in-memory currentUserUuid might be nil even if cache exists
        if let cachedUuid = UserDefaults.standard.string(forKey: Constants.userUuidKey), !cachedUuid.isEmpty {
            return cachedUuid
        }
        return nil
    }
    
    func initializeFlutter() {
        // CRITICAL: Reload theme from cache before initializing engine
        // This ensures Flutter gets the correct theme on first getConfig() call
        reloadThemeFromCache()
        print("📱 FlutterManager: Theme before engine init: \(currentThemeMode)")
        
        guard flutterEngine == nil else {
            // Engine already exists, but ensure method channel is set up
            setupMethodChannelOnEngine()
            print("📱 FlutterManager: Engine already exists, UUID: \(currentUserUuid ?? "nil"), Theme: \(currentThemeMode)")
            return
        }
        
        print("📱 FlutterManager: Initializing Flutter engine")
        print("📱 FlutterManager: UUID before engine init: \(currentUserUuid ?? "nil")")
        print("📱 FlutterManager: Theme before engine init: \(currentThemeMode)")
        
        if currentUserUuid == nil || currentUserUuid!.isEmpty {
            print("⚠️ FlutterManager: WARNING - Initializing engine without UUID! Flutter will receive empty config.")
        }
        
        flutterEngine = FlutterEngine(name: Constants.engineName)
        flutterEngine?.run()
        GeneratedPluginRegistrant.register(with: flutterEngine!)
        
        // Set up method channel on engine's binaryMessenger
        // This ensures it's available when Flutter first calls getConfig()
        setupMethodChannelOnEngine()
        
        print("📱 FlutterManager: Engine initialized, UUID: \(currentUserUuid ?? "nil"), Theme: \(currentThemeMode)")
    }
    
    func setUserInfo(uuid: String, appName: String = Constants.defaultAppName) {
        guard !uuid.isEmpty else {
            print("⚠️ FlutterManager: Attempted to set empty UUID")
            return
        }
        
        // Always set the UUID, even if it's the same, to ensure it's available
        currentUserUuid = uuid
        currentAppName = appName
        
        // Save to persistent storage
        saveUserUuid(uuid)
        
        print("📱 FlutterManager: User UUID set to: \(uuid)")
        
        // If engine is already initialized, we can't change the config it already received
        // But we can ensure the method channel handler has the latest UUID for future calls
        if flutterEngine != nil {
            print("📱 FlutterManager: Engine already exists, updating method channel with new UUID")
            setupMethodChannelOnEngine()
        }
    }
    
    func getFlutterViewController() -> FlutterViewController {
        // Ensure engine is initialized (but UUID should be set before this is called)
        if flutterEngine == nil {
            print("⚠️ FlutterManager: Engine is nil when creating view controller!")
            initializeFlutter()
        }
        
        let controller = FlutterViewController(engine: flutterEngine!, nibName: nil, bundle: nil)
        
        // Set up method channel on THIS view controller's binaryMessenger
        // Do this immediately to ensure it's ready before Flutter calls getConfig()
        setupMethodChannel(on: controller)
        
        print("📱 FlutterManager: Created FlutterViewController")
        print("📱 FlutterManager: Current UUID when creating VC: \(currentUserUuid ?? "nil")")
        
        return controller
    }
    
    // MARK: - Private Methods
    
    private func setupMethodChannelOnEngine() {
        guard let engine = flutterEngine else { return }
        
        let methodChannel = FlutterMethodChannel(
            name: Constants.methodChannelName,
            binaryMessenger: engine.binaryMessenger
        )
        
        print("📱 FlutterManager: Setting up method channel on engine '\(Constants.methodChannelName)'")
        
        methodChannel.setMethodCallHandler { [weak self] call, result in
            print("📱 FlutterManager: Received method call on engine: \(call.method)")
            self?.handleMethodCall(call: call, result: result)
        }
        
        print("📱 FlutterManager: Method channel handler registered on engine")
    }
    
    private func setupMethodChannel(on controller: FlutterViewController) {
        let methodChannel = FlutterMethodChannel(
            name: Constants.methodChannelName,
            binaryMessenger: controller.binaryMessenger
        )
        
        print("📱 FlutterManager: Setting up method channel on view controller '\(Constants.methodChannelName)'")
        
        methodChannel.setMethodCallHandler { [weak self] call, result in
            print("📱 FlutterManager: Received method call on view controller: \(call.method)")
            self?.handleMethodCall(call: call, result: result)
        }
        
        print("📱 FlutterManager: Method channel handler registered on view controller")
    }
    
    private func handleMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        print("📱 FlutterManager: Handling method call '\(call.method)'")
        
        switch call.method {
        case "getConfig":
            let config = buildConfig()
            print("📱 FlutterManager: getConfig called - Current UUID: \(currentUserUuid ?? "nil")")
            print("📱 FlutterManager: Sending config: \(config)")
            result(config)
            
        case "returnToNative":
            handleReturnToNative(arguments: call.arguments, result: result)
            
        case "getDeviceInfo":
            result(buildDeviceInfo())
            
        default:
            result(true)
        }
    }
    
    private func buildConfig() -> [String: Any] {
        let uuid = currentUserUuid ?? ""
        
        // CRITICAL: Always reload theme from cache to ensure we have the latest value
        // This is important because Flutter might call getConfig() multiple times
        // and the theme might have been updated after engine initialization
        reloadThemeFromCache()
        
        let config: [String: Any] = [
            "user_uuid": uuid,
            "app_name": currentAppName,
            "theme_mode": currentThemeMode
        ]
        
        print("📱 FlutterManager: buildConfig() called")
        print("   UUID: \(uuid.isEmpty ? "EMPTY" : uuid)")
        print("   Theme: \(currentThemeMode)")
        print("   Full config: \(config)")
        
        // Verify theme in UserDefaults matches what we're sending
        if let savedTheme = UserDefaults.standard.string(forKey: Constants.themeModeKey) {
            print("   Saved theme in UserDefaults: \(savedTheme)")
            if savedTheme != currentThemeMode {
                print("⚠️ WARNING: Theme mismatch! Saved: \(savedTheme), Current: \(currentThemeMode)")
                // Fix the mismatch by using the saved theme
                currentThemeMode = savedTheme
                let correctedConfig: [String: Any] = [
                    "user_uuid": uuid,
                    "app_name": currentAppName,
                    "theme_mode": currentThemeMode
                ]
                print("   Corrected config: \(correctedConfig)")
                return correctedConfig
            }
        }
        
        if uuid.isEmpty {
            print("⚠️ FlutterManager: WARNING - Building config with empty UUID!")
        } else {
            print("✅ FlutterManager: Building config with UUID: \(uuid), theme: \(currentThemeMode)")
        }
        
        return config
    }
    
    private func buildDeviceInfo() -> [String: Any] {
        [
            "platform": "iOS",
            "version": UIDevice.current.systemVersion,
            "model": UIDevice.current.model
        ]
    }
    
    private func handleReturnToNative(arguments: Any?, result: FlutterResult) {
        print("📱 FlutterManager: handleReturnToNative called with arguments: \(String(describing: arguments))")
        
        guard let args = arguments as? [String: Any] else {
            print("⚠️ FlutterManager: Arguments is not a dictionary")
            result(true)
            return
        }
        
        guard let payload = args["payload"] as? [String: Any] else {
            print("⚠️ FlutterManager: Payload not found in arguments")
            result(true)
            return
        }
        
        guard let action = payload["action"] as? String else {
            print("⚠️ FlutterManager: Action not found in payload")
            result(true)
            return
        }
        
        print("📱 FlutterManager: Processing action: \(action)")
        print("📱 FlutterManager: Delegate is \(delegate == nil ? "nil" : "set")")
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                print("⚠️ FlutterManager: Self is nil in async block")
                return
            }
            
            if action == "logout" {
                print("📱 FlutterManager: Calling logout delegate")
                self.delegate?.flutterDidLogout()
            } else if action == "pay" {
                print("📱 FlutterManager: Processing payment action")
                if let data = payload["data"] as? [String: Any] {
                    print("📱 FlutterManager: Payment data: \(data)")
                    if let item = data["selected_item"] as? [String: Any] {
                        print("📱 FlutterManager: Calling item selected delegate with item: \(item)")
                        self.delegate?.flutterDidSelectItem(item: item)
                    } else {
                        print("⚠️ FlutterManager: selected_item not found in data")
                    }
                } else {
                    print("⚠️ FlutterManager: Data not found in payload")
                }
            } else {
                print("⚠️ FlutterManager: Unknown action: \(action)")
            }
        }
        
        result(true)
    }
}
