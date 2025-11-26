import Flutter
import FlutterPluginRegistrant
import UIKit

protocol FlutterManagerDelegate: AnyObject {
    func flutterDidLogout()
    func flutterDidSelectItem(item: [String: Any])
    func flutterDidDismiss()
}

final class FlutterManager {
    static let shared = FlutterManager()
    
    private var flutterEngine: FlutterEngine?
    weak var delegate: FlutterManagerDelegate?
    
    private var uuid: String {
        get { UserDefaults.standard.string(forKey: "user_uuid") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "user_uuid") }
    }
    
    private var theme: String {
        get { UserDefaults.standard.string(forKey: "theme_mode") ?? "light" }
        set { UserDefaults.standard.set(newValue, forKey: "theme_mode") }
    }
    
    private init() {}
    
    func setUuid(_ value: String) {
        uuid = value
    }
    
    func setTheme(_ value: String) {
        guard value == "light" || value == "dark" else { return }
        theme = value
    }
    
    func getUuid() -> String? {
        let value = uuid
        return value.isEmpty ? nil : value
    }
    
    func getTheme() -> String {
        return theme
    }
    
    func clearCache() {
        uuid = ""
        UserDefaults.standard.synchronize()
        destroyEngine()
    }
    
    func initEngine() {
        guard flutterEngine == nil else { return }
        
        flutterEngine = FlutterEngine(name: "esewa_engine")
        flutterEngine?.run()
        GeneratedPluginRegistrant.register(with: flutterEngine!)
    }
    
    private func destroyEngine() {
        if let engine = flutterEngine {
            engine.viewController?.dismiss(animated: false)
            flutterEngine = nil
            delegate = nil
        }
    }
    
    func createViewController() -> FlutterViewController {
        if flutterEngine == nil {
            initEngine()
        }
        
        let controller = FlutterViewController(engine: flutterEngine!, nibName: nil, bundle: nil)
        setupMethodChannel(on: controller)
        
        return controller
    }
    
    private func setupMethodChannel(on controller: FlutterViewController) {
        let channel = FlutterMethodChannel(
            name: "com.esewa.task/native_bridge",
            binaryMessenger: controller.binaryMessenger
        )
        
        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }
            
            switch call.method {
            case "getConfig":
                result([
                    "user_uuid": self.uuid,
                    "theme_mode": self.theme,
                    "app_name": "eSewa Task"
                ])
                
            case "returnToNative":
                guard let args = call.arguments as? [String: Any] else {
                    result(FlutterError(code: "INVALID", message: nil, details: nil))
                    return
                }
                
                let payload = args["payload"] as? [String: Any]
                let action = payload?["action"] as? String
                
                if action == "logout" {
                    DispatchQueue.main.async {
                        self.delegate?.flutterDidLogout()
                    }
                } else if action == "pay",
                          let data = payload?["data"] as? [String: Any],
                          let selectedItem = data["selected_item"] as? [String: Any] {
                    DispatchQueue.main.async {
                        self.delegate?.flutterDidSelectItem(item: selectedItem)
                    }
                } else if action == "dismiss" {
                    DispatchQueue.main.async {
                        self.delegate?.flutterDidDismiss()
                    }
                }
                
                result(true)
                
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }
}