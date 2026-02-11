# ReadToMe

A macOS desktop app that fetches web articles or opens PDFs, displays the content with formatting and images, and reads it aloud using OpenAI text-to-speech.

Built with SwiftUI, SwiftSoup, PDFKit, and the OpenAI TTS API.

## Requirements

- macOS 14 (Sonoma) or later
- Swift 6.0+ toolchain (included with Xcode 16+)
- An [OpenAI API key](https://platform.openai.com/api-keys) for text-to-speech

## Installation

### Build from source

```bash
git clone https://github.com/Guangyu-Yang/readToMe.git
cd readToMe
bash build.sh
```

This creates a `ReadToMe.app` bundle in the project directory. You can double-click it to launch.

### Install to /Applications

```bash
bash build.sh --install
```

### Development build

```bash
swift build        # debug build
swift build -c release  # release build
swift test         # run tests
```

## Setup

ReadToMe requires an OpenAI API key for the text-to-speech feature. You can provide it in two ways:

1. **In-app settings** — Click the gear icon in the toolbar, enter your API key, and save. The key is stored locally on your machine.

2. **Environment variable** — Set `OPENAI_API_KEY` before launching the app:
   ```bash
   export OPENAI_API_KEY="sk-..."
   open ReadToMe.app
   ```

The app checks the in-app setting first, then falls back to the environment variable.

## Usage

### Reading web articles

1. Paste a URL into the text field at the top of the window
2. Click **Fetch** (or press Enter)
3. The article content is extracted and displayed with its original formatting and images

### Reading PDFs and documents

1. Click **Open File** (or press `Cmd+O`)
2. Select a PDF or DOCX file
3. The text content is extracted and displayed

### Text-to-speech

Once content is loaded:

- Click the **Play** button at the bottom of the window to start reading aloud
- Click **Pause** to pause, and **Play** again to resume
- Click **Stop** to reset playback to the beginning
- Use the **Voice** dropdown in the toolbar to change the TTS voice

Available voices: Alloy, Ash, Ballad, Cedar, Coral, Echo, Fable, Marin, Nova (default), Onyx, Sage, Shimmer, Verse.

### History

- Click the clock icon in the toolbar (or press `Cmd+H`) to toggle the history panel
- Previously fetched articles are saved automatically (up to 100 entries)
- Click any history entry to reload it

### Keyboard shortcuts

| Shortcut | Action |
|----------|--------|
| `Enter` | Fetch the entered URL |
| `Cmd+L` | Focus the URL field |
| `Cmd+O` | Open a file |
| `Cmd+H` | Toggle history panel |
| `Space` | Play / Pause |

## License

MIT
