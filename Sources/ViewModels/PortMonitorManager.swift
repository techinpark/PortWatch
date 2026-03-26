import SwiftUI
import Combine

struct PortWatchSettings: Codable, Sendable {
    var refreshInterval: TimeInterval = 5.0
    var hideSystemPorts: Bool = true
    var minimumPort: Int = 1024
    var blacklistedProcesses: [String] = [
        "ControlCe", "rapportd", "sharingd", "WiFiAgent",
        "identitys", "familycir", "bluetooth", "airplayd"
    ]

    static func load() -> PortWatchSettings {
        guard let data = UserDefaults.standard.data(forKey: "PortWatchSettings"),
              let settings = try? JSONDecoder().decode(PortWatchSettings.self, from: data) else {
            return PortWatchSettings()
        }
        return settings
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults.standard.set(data, forKey: "PortWatchSettings")
    }
}

@MainActor
final class PortMonitorManager: ObservableObject {
    @Published var ports: [PortInfo] = []
    @Published var groupedPorts: [(type: ServiceType, ports: [PortInfo])] = []
    @Published var isScanning: Bool = false
    @Published var errorMessage: String?
    @Published var settings: PortWatchSettings {
        didSet {
            settings.save()
            restartTimer()
        }
    }

    private nonisolated(unsafe) var refreshTimer: Timer?
    private let portScanner = PortScanner()

    var activePortCount: Int { ports.count }

    init() {
        self.settings = PortWatchSettings.load()
        startMonitoring()
    }

    // MARK: - Monitoring

    func startMonitoring() {
        refreshNow()
        restartTimer()
    }

    func stopMonitoring() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    func refreshNow() {
        Task { await performScan() }
    }

    private func restartTimer() {
        refreshTimer?.invalidate()
        refreshTimer = Timer.scheduledTimer(
            withTimeInterval: settings.refreshInterval,
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.performScan()
            }
        }
    }

    private func performScan() async {
        isScanning = true
        defer { isScanning = false }

        do {
            let scannedPorts = try await portScanner.scan()
            let filtered = applyFilters(scannedPorts)
            ports = filtered
            groupedPorts = buildGroupedPorts(filtered)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func applyFilters(_ ports: [PortInfo]) -> [PortInfo] {
        ports.filter { port in
            if settings.hideSystemPorts && port.port < settings.minimumPort {
                return false
            }
            if settings.blacklistedProcesses.contains(where: { port.processName.hasPrefix($0) }) {
                return false
            }
            return true
        }
    }

    private func buildGroupedPorts(_ ports: [PortInfo]) -> [(type: ServiceType, ports: [PortInfo])] {
        let grouped = Dictionary(grouping: ports, by: \.serviceType)
        return ServiceType.allCases
            .compactMap { type in
                guard let items = grouped[type], !items.isEmpty else { return nil }
                return (type: type, ports: items)
            }
    }

    // MARK: - Actions

    func openInBrowser(_ port: PortInfo) {
        guard let url = URL(string: port.url) else { return }
        NSWorkspace.shared.open(url)
    }

    func copyURL(_ port: PortInfo) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(port.url, forType: .string)
    }

    func killProcess(_ port: PortInfo) {
        let alert = NSAlert()
        alert.messageText = "Kill Process?"
        alert.informativeText = "PID \(port.pid) (\(port.processName)) on port \(port.port) will be terminated."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Kill")
        alert.addButton(withTitle: "Cancel")

        NSApp.activate(ignoringOtherApps: true)

        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/kill")
        process.arguments = ["-TERM", "\(port.pid)"]
        try? process.run()
        process.waitUntilExit()

        // Refresh after kill
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.refreshNow()
        }
    }

    func forceKillProcess(_ port: PortInfo) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/kill")
        process.arguments = ["-9", "\(port.pid)"]
        try? process.run()
        process.waitUntilExit()

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.refreshNow()
        }
    }

    func viewLogs(_ port: PortInfo) {
        let script = """
        tell application "Terminal"
            activate
            do script "echo '=== Process Info (PID: \(port.pid)) ===' && ps -p \(port.pid) -o pid,ppid,user,%cpu,%mem,start,command && echo '' && echo '=== Open Files ===' && lsof -p \(port.pid) | head -30"
        end tell
        """
        guard let appleScript = NSAppleScript(source: script) else { return }
        var error: NSDictionary?
        appleScript.executeAndReturnError(&error)
    }

    func viewNetworkConnections(_ port: PortInfo) {
        let script = """
        tell application "Terminal"
            activate
            do script "echo '=== Network Connections (Port: \(port.port)) ===' && lsof -i :\(port.port) -P -n"
        end tell
        """
        guard let appleScript = NSAppleScript(source: script) else { return }
        var error: NSDictionary?
        appleScript.executeAndReturnError(&error)
    }
}
