import Foundation

final class Downloader: ObservableObject {
    @Published var log: String = ""
    @Published var isRunning = false
    @Published var lastError: String?

    @Published var progress: Double = 0          // 0...1
    @Published var percentText: String = ""
    @Published var sizeText: String = ""          // "12.3MiB / 50.0MiB"
    @Published var speedText: String = ""
    @Published var etaText: String = ""

    private var process: Process?
    private var lineBuffer: String = ""

    private static let progressRegex = try! NSRegularExpression(
        pattern: #"\[download\]\s+([\d.]+)% of\s+~?\s*([\d.]+\w+)(?:\s+at\s+([\d.]+\w+/s|Unknown speed))?(?:\s+ETA\s+(\S+))?"#
    )

    static func findExecutable() -> String? {
        if let bundled = Bundle.main.url(forResource: "yt-dlp", withExtension: nil),
           FileManager.default.isExecutableFile(atPath: bundled.path) {
            return bundled.path
        }
        let candidates = [
            "/opt/homebrew/bin/yt-dlp",
            "/usr/local/bin/yt-dlp",
            "/usr/bin/yt-dlp"
        ]
        return candidates.first { FileManager.default.isExecutableFile(atPath: $0) }
    }

    func download(url: String, options: Options) {
        guard !isRunning else { return }
        guard let exe = Downloader.findExecutable() else {
            lastError = "yt-dlp introuvable. Installe-le avec: brew install yt-dlp"
            return
        }
        let trimmedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedURL.isEmpty else {
            lastError = "Colle un lien d'abord."
            return
        }

        lastError = nil
        log = ""
        lineBuffer = ""
        progress = 0
        percentText = ""
        sizeText = ""
        speedText = ""
        etaText = ""
        isRunning = true

        let task = Process()
        task.executableURL = URL(fileURLWithPath: exe)
        task.arguments = ["--newline"] + options.buildArguments(url: trimmedURL)

        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe

        pipe.fileHandleForReading.readabilityHandler = { [weak self] handle in
            let data = handle.availableData
            guard !data.isEmpty, let str = String(data: data, encoding: .utf8) else { return }
            DispatchQueue.main.async {
                self?.consume(str)
            }
        }

        task.terminationHandler = { [weak self] proc in
            DispatchQueue.main.async {
                self?.isRunning = false
                pipe.fileHandleForReading.readabilityHandler = nil
                if proc.terminationStatus != 0 {
                    self?.lastError = "Échec (code \(proc.terminationStatus))."
                } else {
                    self?.progress = 1
                    self?.percentText = "100%"
                    self?.etaText = ""
                    self?.speedText = ""
                }
            }
        }

        do {
            try task.run()
            process = task
        } catch {
            isRunning = false
            lastError = "Erreur lancement: \(error.localizedDescription)"
        }
    }

    func cancel() {
        process?.terminate()
    }

    private func consume(_ chunk: String) {
        log += chunk
        lineBuffer += chunk
        let pieces = lineBuffer.components(separatedBy: CharacterSet(charactersIn: "\n\r"))
        lineBuffer = pieces.last ?? ""
        for line in pieces.dropLast() where !line.isEmpty {
            parseProgress(line)
        }
    }

    private func parseProgress(_ line: String) {
        let range = NSRange(line.startIndex..<line.endIndex, in: line)
        guard let match = Self.progressRegex.firstMatch(in: line, range: range) else { return }

        func group(_ idx: Int) -> String? {
            guard let r = Range(match.range(at: idx), in: line) else { return nil }
            return String(line[r])
        }

        guard let percentStr = group(1), let pct = Double(percentStr) else { return }
        progress = pct / 100
        percentText = "\(percentStr)%"

        let total = group(2) ?? "?"
        if let totalBytes = Self.parseSize(total) {
            let downloaded = totalBytes * (pct / 100)
            sizeText = "\(Self.formatSize(downloaded)) / \(total)"
        } else {
            sizeText = total
        }

        speedText = group(3).flatMap { $0 == "Unknown speed" ? nil : $0 } ?? ""
        etaText = group(4).map { "ETA \($0)" } ?? ""
    }

    private static func parseSize(_ text: String) -> Double? {
        let pattern = #"([\d.]+)(\w+)"#
        guard let re = try? NSRegularExpression(pattern: pattern),
              let m = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let numRange = Range(m.range(at: 1), in: text),
              let unitRange = Range(m.range(at: 2), in: text),
              let value = Double(text[numRange]) else { return nil }

        let unit = text[unitRange].uppercased()
        let multipliers: [String: Double] = [
            "B": 1, "KIB": 1024, "MIB": 1024 * 1024, "GIB": 1024 * 1024 * 1024,
            "KB": 1000, "MB": 1000 * 1000, "GB": 1000 * 1000 * 1000
        ]
        guard let mult = multipliers[unit] else { return nil }
        return value * mult
    }

    private static func formatSize(_ bytes: Double) -> String {
        let units = ["B", "KiB", "MiB", "GiB"]
        var value = bytes
        var unitIndex = 0
        while value >= 1024 && unitIndex < units.count - 1 {
            value /= 1024
            unitIndex += 1
        }
        return String(format: "%.1f%@", value, units[unitIndex])
    }
}
