# VidLoad

App native Mac (SwiftUI) pour télécharger des vidéos en un clic — wrapper autour de [yt-dlp](https://github.com/yt-dlp/yt-dlp).

## Fonctionnalités
- Téléchargement vidéo + audio en meilleure qualité
- Extraction audio MP3
- Sous-titres
- Téléchargement de playlists
- Barre de progression avec vitesse et taille en temps réel
- Binaire universel (Intel + Apple Silicon)

## Installation

Télécharge la dernière version sur la page [Releases](../../releases).

1. Ouvre le `.dmg`, glisse **VidLoad** dans **Applications**
2. Premier lancement : clic droit sur VidLoad → **Ouvrir** (app non signée Apple, à faire une seule fois)
3. Pour fusionner vidéo+audio en haute qualité et extraire le MP3, installe **ffmpeg** :
   ```
   brew install ffmpeg
   ```

## Build depuis les sources

Nécessite Xcode Command Line Tools (Swift 5.9+).

```bash
swift build -c release
```

## Compatibilité
macOS 13+
