import SwiftUI

struct MenuBarView: View {
    @EnvironmentObject var manager: PortMonitorManager

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack {
                Text("PortWatch")
                    .font(.headline)

                Spacer()

                if manager.isScanning {
                    ProgressView()
                        .controlSize(.small)
                }

                Text(verbatim: "\(manager.activePortCount) services")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Divider()

            if manager.ports.isEmpty && !manager.isScanning {
                emptyState
            } else {
                portList
            }

            Divider()

            // Footer actions
            HStack(spacing: 12) {
                Button {
                    manager.refreshNow()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .buttonStyle(.borderless)

                Spacer()

                SettingsLink {
                    Image(systemName: "gear")
                }
                .buttonStyle(.borderless)

                Button {
                    NSApplication.shared.terminate(nil)
                } label: {
                    Image(systemName: "power")
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .frame(width: 340)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "moon.zzz")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("No services running")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }

    // MARK: - Port List

    private var portList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 2) {
                ForEach(manager.groupedPorts, id: \.type) { group in
                    // Section header
                    Text(group.type.friendlyLabel)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .padding(.horizontal, 16)
                        .padding(.top, 10)
                        .padding(.bottom, 4)

                    ForEach(group.ports) { port in
                        PortRowView(port: port)
                    }
                }
            }
            .padding(.bottom, 4)
        }
        .frame(maxHeight: 360)
    }
}
