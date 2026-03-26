import Foundation

struct PortInfo: Identifiable, Hashable, Sendable {
    let id: String
    let port: Int
    let pid: Int
    let processName: String
    let user: String
    let address: String
    let serviceType: ServiceType
    let serviceName: String
    let projectPath: String
    let projectName: String

    var url: String { "http://localhost:\(port)" }

    var isResponding: Bool { true }

    var friendlyDescription: String {
        if !projectName.isEmpty {
            return "\(serviceName) — \(projectName)"
        }
        return serviceName
    }

    init(
        port: Int,
        pid: Int,
        processName: String,
        user: String,
        address: String,
        serviceType: ServiceType,
        serviceName: String,
        projectPath: String = "",
        projectName: String = ""
    ) {
        self.id = "\(pid):\(port)"
        self.port = port
        self.pid = pid
        self.processName = processName
        self.user = user
        self.address = address
        self.serviceType = serviceType
        self.serviceName = serviceName
        self.projectPath = projectPath
        self.projectName = projectName
    }
}
