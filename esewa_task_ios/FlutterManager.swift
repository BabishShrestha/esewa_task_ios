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
    }
    
    private var flutterEngine: FlutterEngine?
    private var methodChannel: FlutterMethodChannel?
    weak var delegate: FlutterManagerDelegate?
    
    private var currentUserUuid: String?
    private var currentAppName: String = Constants.defaultAppName
    
    private init() {}
    
    func initializeFlutter() {
        guard flutterEngine == nil else { return }
        
        flutterEngine = FlutterEngine(name: Constants.engineName)
        flutterEngine?.run()
        GeneratedPluginRegistrant.register(with: flutterEngine!)
        setupMethodChannel()
    }
    
    func setUserInfo(uuid: String, appName: String = Constants.defaultAppName) {
        guard !uuid.isEmpty, currentUserUuid != uuid else { return }
        currentUserUuid = uuid
        currentAppName = appName
    }
    
    func getFlutterViewController() -> FlutterViewController {
        if flutterEngine == nil {
            initializeFlutter()
        }
        return FlutterViewController(engine: flutterEngine!, nibName: nil, bundle: nil)
    }
    
    // MARK: - Private Methods
    
    private func setupMethodChannel() {
        guard let engine = flutterEngine else { return }
        
        methodChannel = FlutterMethodChannel(
            name: Constants.methodChannelName,
            binaryMessenger: engine.binaryMessenger
        )
        
        methodChannel?.setMethodCallHandler { [weak self] call, result in
            self?.handleMethodCall(call: call, result: result)
        }
    }
    
    private func handleMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getConfig":
            result(buildConfig())
            
        case "returnToNative":
            handleReturnToNative(arguments: call.arguments, result: result)
            
        case "getDeviceInfo":
            result(buildDeviceInfo())
            
        default:
            result(true)
        }
    }
    
    private func buildConfig() -> [String: Any] {
        [
            "user_uuid": currentUserUuid ?? "",
            "app_name": currentAppName,
            "theme_mode": "light"
        ]
    }
    
    private func buildDeviceInfo() -> [String: Any] {
        [
            "platform": "iOS",
            "version": UIDevice.current.systemVersion,
            "model": UIDevice.current.model
        ]
    }
    
    private func handleReturnToNative(arguments: Any?, result: FlutterResult) {
        guard let args = arguments as? [String: Any],
              let payload = args["payload"] as? [String: Any],
              let action = payload["action"] as? String else {
            result(true)
            return
        }
        
        DispatchQueue.main.async { [weak self] in
            if action == "logout" {
                self?.delegate?.flutterDidLogout()
            } else if action == "pay",
                      let data = payload["data"] as? [String: Any],
                      let item = data["selected_item"] as? [String: Any] {
                self?.delegate?.flutterDidSelectItem(item: item)
            }
        }
        
        result(true)
    }
}
