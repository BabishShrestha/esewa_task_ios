//
//  esewa_task_iosApp.swift
//  esewa_task_ios
//
//  Created by Diwash Sapkota on 26/11/2025.
//

import SwiftUI

@main
struct esewa_task_iosApp: App {
    init() {
        // Initialize Flutter engine early in app lifecycle
        FlutterManager.shared.initializeFlutter()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
