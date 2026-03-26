import SwiftUI

@main
struct PortWatchApp: App {
    @StateObject private var manager = PortMonitorManager()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(manager)
        } label: {
            Label(
                manager.activePortCount > 0
                    ? "\(manager.activePortCount)"
                    : "",
                systemImage: "network"
            )
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(manager)
        }
    }
}
