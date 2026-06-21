import SwiftUI

struct ContentView: View {
    @StateObject private var options = Options()
    @StateObject private var downloader = Downloader()
    @State private var urlText = ""
    @State private var showOptions = false
    @State private var showLog = false

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Spacer()
                Button {
                    showOptions = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .buttonStyle(.borderless)
            }

            Text("VidLoad")
                .font(.title2).bold()

            TextField("Colle le lien de la vidéo ici", text: $urlText)
                .textFieldStyle(.roundedBorder)
                .frame(width: 380)
                .onSubmit { startDownload() }

            HStack(spacing: 12) {
                Button {
                    if let clip = NSPasteboard.general.string(forType: .string) {
                        urlText = clip
                    }
                } label: {
                    Label("Coller", systemImage: "doc.on.clipboard")
                }

                Button {
                    startDownload()
                } label: {
                    if downloader.isRunning {
                        ProgressView().controlSize(.small)
                    } else {
                        Label("Télécharger", systemImage: "arrow.down.circle.fill")
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(downloader.isRunning)

                if downloader.isRunning {
                    Button(role: .destructive) {
                        downloader.cancel()
                    } label: {
                        Label("Annuler", systemImage: "xmark.circle")
                    }
                }
            }

            if downloader.isRunning || downloader.progress > 0 {
                VStack(spacing: 4) {
                    ProgressView(value: downloader.progress)
                        .frame(width: 380)
                    HStack {
                        Text(downloader.percentText)
                        Spacer()
                        Text(downloader.sizeText)
                        Spacer()
                        Text(downloader.speedText)
                        Spacer()
                        Text(downloader.etaText)
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 380)
                }
            }

            if let error = downloader.lastError {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.callout)
            }

            DisclosureGroup("Détails", isExpanded: $showLog) {
                ScrollView {
                    Text(downloader.log.isEmpty ? "Aucune activité." : downloader.log)
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }
                .frame(height: 180)
            }
            .frame(width: 420)
        }
        .padding(30)
        .frame(width: 460)
        .sheet(isPresented: $showOptions) {
            OptionsView(options: options)
        }
    }

    private func startDownload() {
        downloader.download(url: urlText, options: options)
    }
}
