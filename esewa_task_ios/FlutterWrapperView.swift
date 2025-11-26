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
    
    func makeUIViewController(context: Context) -> FlutterViewController {
        FlutterManager.shared.initializeFlutter()
        
        if !userUuid.isEmpty {
            FlutterManager.shared.setUserInfo(uuid: userUuid)
        }
        
        let coordinator = FlutterCoordinator(
            onLogout: { dismiss() },
            onItemSelected: { item in
                selectedItem.wrappedValue = item
                dismiss()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showItemResult.wrappedValue = true
                }
            }
        )
        
        FlutterManager.shared.delegate = coordinator
        return FlutterManager.shared.getFlutterViewController()
    }
    
    func updateUIViewController(_ uiViewController: FlutterViewController, context: Context) {}
}

private final class FlutterCoordinator: FlutterManagerDelegate {
    private let onLogout: () -> Void
    private let onItemSelected: ([String: Any]) -> Void
    
    init(onLogout: @escaping () -> Void, onItemSelected: @escaping ([String: Any]) -> Void) {
        self.onLogout = onLogout
        self.onItemSelected = onItemSelected
    }
    
    func flutterDidLogout() {
        onLogout()
    }
    
    func flutterDidSelectItem(item: [String: Any]) {
        onItemSelected(item)
    }
}
