import SwiftUI
import Flutter

struct FlutterWrapperView: UIViewControllerRepresentable {
    let userUuid: String
    let onLogout: () -> Void
    let onPayment: ([String: Any]) -> Void
    let onDismiss: () -> Void
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onLogout: onLogout, onPayment: onPayment, onDismiss: onDismiss)
    }
    
    func makeUIViewController(context: Context) -> FlutterViewController {
        FlutterManager.shared.setUuid(userUuid)
        let coordinator = context.coordinator
        FlutterManager.shared.delegate = coordinator
        
        let controller = FlutterManager.shared.createViewController()
        return controller
    }
    
    func updateUIViewController(_ uiViewController: FlutterViewController, context: Context) {
        let coordinator = context.coordinator
        if FlutterManager.shared.delegate !== coordinator {
            FlutterManager.shared.delegate = coordinator
        }
    }
    
    static func dismantleUIViewController(_ uiViewController: FlutterViewController, coordinator: Coordinator) {
    }
    
    class Coordinator: FlutterManagerDelegate {
        let onLogout: () -> Void
        let onPayment: ([String: Any]) -> Void
        let onDismiss: () -> Void
        
        init(onLogout: @escaping () -> Void, onPayment: @escaping ([String: Any]) -> Void, onDismiss: @escaping () -> Void) {
            self.onLogout = onLogout
            self.onPayment = onPayment
            self.onDismiss = onDismiss
        }
        
        func flutterDidLogout() {
            DispatchQueue.main.async {
                self.onLogout()
            }
        }
        
        func flutterDidSelectItem(item: [String: Any]) {
            DispatchQueue.main.async {
                self.onPayment(item)
            }
        }
        
        func flutterDidDismiss() {
            DispatchQueue.main.async {
                self.onDismiss()
            }
        }
    }
}