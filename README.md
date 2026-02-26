# HandyTranslate iOS

iOS keyboard extension that instantly translates text between Turkish and English using OpenAI API.

## How It Works

1. Type your message in any app (WhatsApp, Slack, Notes, etc.)
2. Hold 🌐 → switch to **HandyTranslate** keyboard
3. Translation happens automatically — text is replaced and keyboard switches back

One tap. No copy-paste. No leaving the app.

## Features

- **Auto-translate on switch** — no button to press, just switch to the keyboard
- **Auto-return** — switches back to your previous keyboard after translation
- **Works everywhere** — WhatsApp, Slack, Notes, Safari, any app with a text field
- **Lightweight** — pure UIKit keyboard extension, minimal memory footprint
- **Auto-detect language** — Turkish → English, English → Turkish

## Requirements

- iOS 16.0+
- OpenAI API key

## Setup

1. Install [xcodegen](https://github.com/yonaskolb/XcodeGen):
   ```bash
   brew install xcodegen
   ```
2. Generate the Xcode project:
   ```bash
   xcodegen generate
   ```
3. Build and install on your device via Xcode
4. Open the HandyTranslate app → enter your OpenAI API key → Save
5. Go to **Settings → General → Keyboard → Keyboards → Add New Keyboard**
6. Select **HandyTranslate** and enable **Allow Full Access**
7. **Tip:** Move your primary language keyboard to the top of the list so auto-return goes back to the right keyboard

## Tech Stack

- Swift / UIKit
- OpenAI API (gpt-4o-mini)
- iOS Keyboard Extension with `textDocumentProxy`
- App Groups for API key sharing between app and extension

## Project Structure

```
iOS/                → Main app (settings, API key input)
KeyboardExtension/  → Keyboard extension (auto-translate on switch)
Shared/             → Swift Package (OpenAI client, TranslationService, settings)
project.yml         → XcodeGen configuration
```
