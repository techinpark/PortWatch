import Foundation

struct ServiceDetector: Sendable {

    struct ServiceInfo: Sendable {
        let name: String
        let type: ServiceType
    }

    func detect(processName: String, port: Int) -> ServiceInfo {
        if let byProcess = detectByProcess(processName, port: port) {
            return byProcess
        }
        if let byPort = detectByPort(port) {
            return byPort
        }
        return ServiceInfo(name: processName, type: .other)
    }

    // MARK: - Tier 1: Process Name

    private func detectByProcess(_ name: String, port: Int) -> ServiceInfo? {
        let lowered = name.lowercased()

        // Database processes
        if lowered.hasPrefix("redis") {
            return ServiceInfo(name: "Redis", type: .database)
        }
        if lowered.hasPrefix("postgres") || lowered.hasPrefix("postmaster") {
            return ServiceInfo(name: "PostgreSQL", type: .database)
        }
        if lowered.hasPrefix("mysqld") {
            return ServiceInfo(name: "MySQL", type: .database)
        }
        if lowered.hasPrefix("mongod") || lowered.hasPrefix("mongos") {
            return ServiceInfo(name: "MongoDB", type: .database)
        }

        // Node.js - refine by port
        if lowered == "node" {
            return detectNodeService(port: port)
        }

        // Python
        if lowered.hasPrefix("python") {
            let serviceName = detectPythonService(port: port)
            return ServiceInfo(name: serviceName, type: .backend)
        }

        // Ruby
        if lowered == "ruby" || lowered.hasPrefix("puma") || lowered.hasPrefix("unicorn") {
            return ServiceInfo(name: "Ruby/Rails", type: .backend)
        }

        // Java
        if lowered == "java" {
            return ServiceInfo(name: "Java", type: .backend)
        }

        // Go
        if lowered == "go" || lowered.hasPrefix("main") {
            return nil // too generic, fall through to port detection
        }

        // Elixir/Phoenix
        if lowered.hasPrefix("beam") {
            return ServiceInfo(name: "Elixir/Phoenix", type: .backend)
        }

        // PHP
        if lowered.hasPrefix("php") {
            return ServiceInfo(name: "PHP", type: .backend)
        }

        // Nginx/Apache
        if lowered.hasPrefix("nginx") {
            return ServiceInfo(name: "Nginx", type: .backend)
        }
        if lowered.hasPrefix("httpd") || lowered.hasPrefix("apache") {
            return ServiceInfo(name: "Apache", type: .backend)
        }

        return nil
    }

    private func detectNodeService(port: Int) -> ServiceInfo {
        let frontendPorts: Set<Int> = [3000, 3001, 4200, 5173, 5174, 1234, 8081, 19006]
        if frontendPorts.contains(port) {
            let name = nodePortName(port)
            return ServiceInfo(name: name, type: .frontend)
        }
        return ServiceInfo(name: "Node.js", type: .backend)
    }

    private func nodePortName(_ port: Int) -> String {
        switch port {
        case 3000: return "React/Next.js"
        case 3001: return "Dev Server"
        case 4200: return "Angular"
        case 5173, 5174: return "Vite"
        case 1234: return "Parcel"
        case 8081: return "Metro (React Native)"
        case 19006: return "Expo"
        default: return "Node.js"
        }
    }

    private func detectPythonService(port: Int) -> String {
        switch port {
        case 8000: return "Django/FastAPI"
        case 5000: return "Flask"
        case 8888: return "Jupyter"
        default: return "Python"
        }
    }

    // MARK: - Tier 2: Port Number

    private static let portMap: [Int: ServiceInfo] = [
        // Frontend
        3000: ServiceInfo(name: "React/Next.js", type: .frontend),
        3001: ServiceInfo(name: "Dev Server", type: .frontend),
        4200: ServiceInfo(name: "Angular", type: .frontend),
        5173: ServiceInfo(name: "Vite", type: .frontend),
        5174: ServiceInfo(name: "Vite", type: .frontend),
        1234: ServiceInfo(name: "Parcel", type: .frontend),
        8081: ServiceInfo(name: "Metro", type: .frontend),
        19006: ServiceInfo(name: "Expo", type: .frontend),
        // Backend
        8000: ServiceInfo(name: "Django/FastAPI", type: .backend),
        8080: ServiceInfo(name: "HTTP Server", type: .backend),
        4000: ServiceInfo(name: "Phoenix", type: .backend),
        5000: ServiceInfo(name: "Flask", type: .backend),
        9090: ServiceInfo(name: "Prometheus", type: .backend),
        // Database
        3306: ServiceInfo(name: "MySQL", type: .database),
        5432: ServiceInfo(name: "PostgreSQL", type: .database),
        6379: ServiceInfo(name: "Redis", type: .database),
        27017: ServiceInfo(name: "MongoDB", type: .database),
        5672: ServiceInfo(name: "RabbitMQ", type: .database),
        9200: ServiceInfo(name: "Elasticsearch", type: .database),
    ]

    private func detectByPort(_ port: Int) -> ServiceInfo? {
        Self.portMap[port]
    }
}
