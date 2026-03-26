import Foundation

enum ServiceType: String, CaseIterable, Comparable, Sendable {
    case frontend = "Frontend"
    case backend = "Backend"
    case database = "Database"
    case other = "Other"

    var icon: String {
        switch self {
        case .frontend: return "globe"
        case .backend: return "server.rack"
        case .database: return "cylinder"
        case .other: return "network"
        }
    }

    var friendlyLabel: String {
        switch self {
        case .frontend: return "Web Apps"
        case .backend: return "API Servers"
        case .database: return "Databases"
        case .other: return "Other Services"
        }
    }

    var sortOrder: Int {
        switch self {
        case .frontend: return 0
        case .backend: return 1
        case .database: return 2
        case .other: return 3
        }
    }

    static func < (lhs: ServiceType, rhs: ServiceType) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }
}
