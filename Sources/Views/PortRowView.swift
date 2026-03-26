import SwiftUI

struct PortRowView: View {
    let port: PortInfo
    @EnvironmentObject var manager: PortMonitorManager
    @State private var isHovering = false

    var body: some View {
        HStack(spacing: 10) {
            // Status dot
            Circle()
                .fill(.green)
                .frame(width: 8, height: 8)

            // Service info
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(port.serviceName)
                        .font(.subheadline)
                        .fontWeight(.medium)

                    Text(verbatim: ":\(port.port)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 4) {
                    if !port.projectName.isEmpty {
                        Image(systemName: "folder")
                            .font(.caption2)
                        Text(port.projectName)
                            .font(.caption)
                    } else {
                        Image(systemName: "gearshape")
                            .font(.caption2)
                        Text(port.processName)
                            .font(.caption)
                    }
                }
                .foregroundStyle(.tertiary)
            }

            Spacer()

            // Quick actions
            HStack(spacing: 4) {
                ActionButton(icon: "safari", tooltip: "Open in Browser") {
                    manager.openInBrowser(port)
                }

                ActionButton(icon: "doc.on.doc", tooltip: "Copy URL") {
                    manager.copyURL(port)
                }

                MenuButton(port: port)
            }
            .opacity(isHovering ? 1 : 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .background(isHovering ? Color.primary.opacity(0.06) : .clear)
        .cornerRadius(6)
        .onHover { hovering in
            isHovering = hovering
        }
        .onTapGesture {
            manager.openInBrowser(port)
        }
    }
}

// MARK: - Action Button

private struct ActionButton: View {
    let icon: String
    let tooltip: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.caption)
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.borderless)
        .help(tooltip)
    }
}

// MARK: - More Menu

private struct MenuButton: View {
    let port: PortInfo
    @EnvironmentObject var manager: PortMonitorManager

    var body: some View {
        Menu {
            Section {
                Label {
                    Text(verbatim: "PID \(port.pid) · \(port.processName)")
                } icon: {
                    Image(systemName: "info.circle")
                }

                if !port.projectPath.isEmpty {
                    Label {
                        Text(verbatim: port.projectPath)
                    } icon: {
                        Image(systemName: "folder")
                    }
                }
            }

            Divider()

            Button {
                manager.viewLogs(port)
            } label: {
                Label("Process Details", systemImage: "text.alignleft")
            }

            Button {
                manager.viewNetworkConnections(port)
            } label: {
                Label("Network Connections", systemImage: "network")
            }

            Divider()

            Button(role: .destructive) {
                manager.killProcess(port)
            } label: {
                Label("Stop Service", systemImage: "stop.circle")
            }

            Button(role: .destructive) {
                manager.forceKillProcess(port)
            } label: {
                Label("Force Stop", systemImage: "xmark.octagon")
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.caption)
                .frame(width: 22, height: 22)
        }
        .menuStyle(.borderlessButton)
        .frame(width: 22)
    }
}
