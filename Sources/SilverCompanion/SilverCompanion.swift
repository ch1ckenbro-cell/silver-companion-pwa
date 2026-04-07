import AppKit
import SwiftUI

@main
struct SilverCompanionApp: App {
    @StateObject private var store = AppStore()

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        WindowGroup("银龄全景助手") {
            RootView()
                .environmentObject(store)
                .frame(minWidth: 1280, minHeight: 820)
                .preferredColorScheme(.light)
        }
        .defaultSize(width: 1440, height: 920)
    }
}
