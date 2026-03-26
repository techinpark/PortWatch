import Foundation

struct PortScanner: Sendable {

    private let serviceDetector = ServiceDetector()

    func scan() async throws -> [PortInfo] {
        let output = try await runCommand(
            "/usr/sbin/lsof",
            arguments: ["-iTCP", "-sTCP:LISTEN", "-P", "-n"]
        )
        let rawPorts = parseLsofOutput(output)

        guard !rawPorts.isEmpty else { return [] }

        let pids = rawPorts.map(\.pid)
        let cwdMap = await resolveCWDs(pids: pids)

        return rawPorts.map { port in
            let cwd = cwdMap[port.pid] ?? ""
            let projectName = extractProjectName(from: cwd)
            return PortInfo(
                port: port.port,
                pid: port.pid,
                processName: port.processName,
                user: port.user,
                address: port.address,
                serviceType: port.serviceType,
                serviceName: port.serviceName,
                projectPath: cwd,
                projectName: projectName
            )
        }
    }

    // MARK: - CWD Resolution

    private func resolveCWDs(pids: [Int]) async -> [Int: String] {
        let pidList = pids.map(String.init).joined(separator: ",")
        let output = (try? await runCommand(
            "/usr/sbin/lsof",
            arguments: ["-a", "-d", "cwd", "-Fn", "-p", pidList]
        )) ?? ""

        var result: [Int: String] = [:]
        var currentPid: Int?

        for line in output.components(separatedBy: .newlines) {
            if line.hasPrefix("p") {
                currentPid = Int(line.dropFirst())
            } else if line.hasPrefix("n"), let pid = currentPid {
                result[pid] = String(line.dropFirst())
            }
        }

        return result
    }

    private func extractProjectName(from path: String) -> String {
        guard !path.isEmpty else { return "" }

        let url = URL(fileURLWithPath: path)
        let name = url.lastPathComponent

        let ignoredDirs: Set<String> = [
            "/", "Users", "home", "tmp", "var", "private", "usr", "bin", "sbin"
        ]
        if ignoredDirs.contains(name) || name.hasPrefix(".") {
            return ""
        }

        return name
    }

    // MARK: - Command Execution

    private func runCommand(_ path: String, arguments: [String]) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            let process = Process()
            process.executableURL = URL(fileURLWithPath: path)
            process.arguments = arguments

            let stdout = Pipe()
            process.standardOutput = stdout
            process.standardError = Pipe()

            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
                return
            }

            process.waitUntilExit()

            let data = stdout.fileHandleForReading.readDataToEndOfFile()
            let output = String(data: data, encoding: .utf8) ?? ""
            continuation.resume(returning: output)
        }
    }

    // MARK: - Parsing

    private func parseLsofOutput(_ output: String) -> [PortInfo] {
        let lines = output.components(separatedBy: .newlines)
        var seen = Set<String>()
        var results: [PortInfo] = []

        for line in lines {
            guard !line.isEmpty, !line.hasPrefix("COMMAND") else { continue }

            let fields = line.split(separator: " ", omittingEmptySubsequences: true)
            guard fields.count >= 9 else { continue }

            let processName = String(fields[0])
            guard let pid = Int(fields[1]) else { continue }
            let user = String(fields[2])

            let nameField = String(fields[8])
            guard let (address, port) = parseAddressPort(nameField) else { continue }

            let dedupeKey = "\(pid):\(port)"
            guard !seen.contains(dedupeKey) else { continue }
            seen.insert(dedupeKey)

            let service = serviceDetector.detect(processName: processName, port: port)

            let portInfo = PortInfo(
                port: port,
                pid: pid,
                processName: processName,
                user: user,
                address: address,
                serviceType: service.type,
                serviceName: service.name
            )
            results.append(portInfo)
        }

        return results.sorted { $0.port < $1.port }
    }

    private func parseAddressPort(_ nameField: String) -> (address: String, port: Int)? {
        var cleaned = nameField
        if let parenRange = cleaned.range(of: " (LISTEN)") {
            cleaned = String(cleaned[cleaned.startIndex..<parenRange.lowerBound])
        }

        guard let lastColon = cleaned.lastIndex(of: ":") else { return nil }
        let portStr = String(cleaned[cleaned.index(after: lastColon)...])
        let address = String(cleaned[cleaned.startIndex..<lastColon])

        guard let port = Int(portStr) else { return nil }
        return (address, port)
    }
}
