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
    
    var body: some View {
        LoginView(selectedItem: $selectedItem, showItemResult: $showItemResult)
            .sheet(isPresented: $showItemResult) {
                if let item = selectedItem {
                    ItemResultView(selectedItem: item)
                }
            }
    }
}

#Preview {
    ContentView()
}
