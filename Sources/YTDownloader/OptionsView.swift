import SwiftUI
import AppKit

struct OptionsView: View {
    @ObservedObject var options: Options
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Options").font(.title3).bold()

            VStack(alignment: .leading, spacing: 4) {
                Text("Dossier de destination")
                HStack {
                    Text(options.outputFolder)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Choisir…") { pickFolder() }
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Qualité")
                Picker("", selection: $options.quality) {
                    ForEach(QualityMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .labelsHidden()
            }

            if options.quality == .custom {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Format yt-dlp personnalisé (ex: bestvideo+bestaudio/best)")
                    TextField("", text: $options.customFormat)
                        .textFieldStyle(.roundedBorder)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Modèle de nom de fichier")
                TextField("", text: $options.filenameTemplate)
                    .textFieldStyle(.roundedBorder)
            }

            Toggle("Télécharger les sous-titres", isOn: $options.downloadSubtitles)

            if options.downloadSubtitles {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Langue des sous-titres (ex: fr, en)")
                    TextField("", text: $options.subtitleLang)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Éléments de playlist (ex: 1-5), laisser vide = tout")
                TextField("", text: $options.playlistItems)
                    .textFieldStyle(.roundedBorder)
            }

            HStack {
                Spacer()
                Button("Fermer") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 420)
    }

    private func pickFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        if panel.runModal() == .OK, let url = panel.url {
            options.outputFolder = url.path
        }
    }
}
