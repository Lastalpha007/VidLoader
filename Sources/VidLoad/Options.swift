import Foundation

enum QualityMode: String, CaseIterable, Identifiable {
    case best = "Meilleure qualité (vidéo+audio)"
    case audioMP3 = "Audio seulement (MP3)"
    case audioBest = "Audio seulement (meilleur format)"
    case custom = "Format personnalisé"

    var id: String { rawValue }
}

final class Options: ObservableObject {
    @Published var outputFolder: String {
        didSet { UserDefaults.standard.set(outputFolder, forKey: "outputFolder") }
    }
    @Published var quality: QualityMode {
        didSet { UserDefaults.standard.set(quality.rawValue, forKey: "quality") }
    }
    @Published var customFormat: String {
        didSet { UserDefaults.standard.set(customFormat, forKey: "customFormat") }
    }
    @Published var filenameTemplate: String {
        didSet { UserDefaults.standard.set(filenameTemplate, forKey: "filenameTemplate") }
    }
    @Published var downloadSubtitles: Bool {
        didSet { UserDefaults.standard.set(downloadSubtitles, forKey: "downloadSubtitles") }
    }
    @Published var subtitleLang: String {
        didSet { UserDefaults.standard.set(subtitleLang, forKey: "subtitleLang") }
    }
    @Published var playlistItems: String {
        didSet { UserDefaults.standard.set(playlistItems, forKey: "playlistItems") }
    }

    init() {
        let defaults = UserDefaults.standard
        self.outputFolder = defaults.string(forKey: "outputFolder")
            ?? FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first?.path
            ?? NSHomeDirectory() + "/Downloads"
        self.quality = QualityMode(rawValue: defaults.string(forKey: "quality") ?? "") ?? .best
        self.customFormat = defaults.string(forKey: "customFormat") ?? "bestvideo+bestaudio/best"
        self.filenameTemplate = defaults.string(forKey: "filenameTemplate") ?? "%(title)s.%(ext)s"
        self.downloadSubtitles = defaults.bool(forKey: "downloadSubtitles")
        self.subtitleLang = defaults.string(forKey: "subtitleLang") ?? "fr"
        self.playlistItems = defaults.string(forKey: "playlistItems") ?? ""
    }

    func buildArguments(url: String) -> [String] {
        var args: [String] = []

        switch quality {
        case .best:
            args += ["-f", "bestvideo+bestaudio/best"]
        case .audioMP3:
            args += ["-x", "--audio-format", "mp3"]
        case .audioBest:
            args += ["-x"]
        case .custom:
            args += ["-f", customFormat]
        }

        if downloadSubtitles {
            args += ["--write-sub", "--sub-lang", subtitleLang]
        }

        if !playlistItems.trimmingCharacters(in: .whitespaces).isEmpty {
            args += ["--playlist-items", playlistItems]
        }

        args += ["-o", "\(outputFolder)/\(filenameTemplate)"]
        args += [url]
        return args
    }
}
