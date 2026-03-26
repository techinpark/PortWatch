import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var manager: PortMonitorManager

    var body: some View {
        TabView {
            GeneralSettingsView()
                .environmentObject(manager)
                .tabItem {
                    Label("General", systemImage: "gear")
                }

            FilterSettingsView()
                .environmentObject(manager)
                .tabItem {
                    Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                }
        }
        .frame(width: 400, height: 300)
    }
}

// MARK: - General Settings

struct GeneralSettingsView: View {
    @EnvironmentObject var manager: PortMonitorManager

    var body: some View {
        Form {
            Section("Refresh") {
                HStack {
                    Text("Refresh Interval")
                    Spacer()
                    Picker("", selection: Binding(
                        get: { manager.settings.refreshInterval },
                        set: { manager.settings.refreshInterval = $0 }
                    )) {
                        Text("1 second").tag(1.0 as TimeInterval)
                        Text("3 seconds").tag(3.0 as TimeInterval)
                        Text("5 seconds").tag(5.0 as TimeInterval)
                        Text("10 seconds").tag(10.0 as TimeInterval)
                        Text("30 seconds").tag(30.0 as TimeInterval)
                    }
                    .frame(width: 150)
                }
            }

            Section("Info") {
                HStack {
                    Text("Active Ports")
                    Spacer()
                    Text("\(manager.activePortCount)")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}

// MARK: - Filter Settings

struct FilterSettingsView: View {
    @EnvironmentObject var manager: PortMonitorManager

    var body: some View {
        Form {
            Section("Port Filtering") {
                Toggle("Hide System Ports", isOn: Binding(
                    get: { manager.settings.hideSystemPorts },
                    set: { manager.settings.hideSystemPorts = $0 }
                ))

                HStack {
                    Text("Minimum Port")
                    Spacer()
                    TextField("1024", value: Binding(
                        get: { manager.settings.minimumPort },
                        set: { manager.settings.minimumPort = $0 }
                    ), format: .number)
                    .frame(width: 80)
                    .textFieldStyle(.roundedBorder)
                }
            }

            Section("Blacklisted Processes") {
                Text("Comma-separated process names to hide:")
                    .font(.caption)
                    .foregroundColor(.secondary)

                TextField(
                    "e.g., ControlCe, rapportd",
                    text: Binding(
                        get: {
                            manager.settings.blacklistedProcesses.joined(separator: ", ")
                        },
                        set: { newValue in
                            manager.settings.blacklistedProcesses = newValue
                                .split(separator: ",")
                                .map { $0.trimmingCharacters(in: .whitespaces) }
                                .filter { !$0.isEmpty }
                        }
                    )
                )
                .textFieldStyle(.roundedBorder)
            }
        }
        .formStyle(.grouped)
        .padding()
    }
}
