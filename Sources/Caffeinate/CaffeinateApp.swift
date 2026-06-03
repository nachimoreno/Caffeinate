import SwiftUI

@main
struct CaffeinateApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        MenuBarExtra {
            ContentView()
                .environmentObject(state)
        } label: {
            HStack(spacing: 3) {
                Image(systemName: state.isActive ? "cup.and.saucer.fill" : "cup.and.saucer")
                if let text = state.menuBarText {
                    Text(text)
                        .font(.system(size: 11, design: .monospaced))
                }
            }
        }
        .menuBarExtraStyle(.window)
    }
}
