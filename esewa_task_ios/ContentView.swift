import SwiftUI

struct ContentView: View {
    @State private var selectedItem: [String: Any]?
    @State private var showFlutter = false
    @State private var userUuid: String = ""
    
    var body: some View {
        Group {
            if showFlutter {
                FlutterWrapperView(
                    userUuid: userUuid,
                    onLogout: handleLogout,
                    onPayment: handleItemSelected,
                    onDismiss: handleDismiss
                )
            } else {
                LoginView(onLoginSuccess: handleLogin)
            }
        }
        .sheet(item: Binding(
            get: { selectedItem.map { ItemWrapper(data: $0) } },
            set: { selectedItem = $0?.data }
        )) { item in
            ItemResultView(selectedItem: item.data)
        }
        .onAppear {
            checkCache()
        }
    }
    
    private func checkCache() {
        if let cached = FlutterManager.shared.getUuid() {
            userUuid = cached
            showFlutter = true
        }
    }
    
    private func handleLogin(uuid: String) {
        userUuid = uuid
        showFlutter = true
    }
    
    private func handleLogout() {
        FlutterManager.shared.clearCache()
        showFlutter = false
        userUuid = ""
        selectedItem = nil
    }
    
    private func handleItemSelected(_ item: [String: Any]) {
        selectedItem = item
    }
    
    private func handleDismiss() {
        showFlutter = false
    }
}

struct ItemWrapper: Identifiable {
    let id = UUID()
    let data: [String: Any]
}

#Preview {
    ContentView()
}
