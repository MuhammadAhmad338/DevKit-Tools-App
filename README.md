# DevKit Tools Mobile

An offline-first Flutter toolkit for Android and iOS. The first milestone includes:

- JSON formatting, validation, and minification
- Base64 and URL encoding/decoding
- local JWT inspection (decoding only; no signature verification)
- UUID v4 and customizable password generation
- word, character, line, and reading-time counts
- Unix timestamp and ISO date conversion
- HTML entity escaping and unescaping
- text case, number base, query parameter, JSON string, and color conversion
- persistent favorites, recent-tool history, and theme preference
- Gemini AI chat with direct and server-backed connection modes
- streaming Gemini responses with Markdown-formatted chat output
- bundled Plus Jakarta Sans typography and branded native/animated splash screens
- Lucide icons throughout the mobile interface

## Run

```sh
flutter pub get
flutter run
```

Most tools work without a network connection. The recommended AI setup points the app at the deployed Next.js server:

```sh
flutter run --dart-define=CHAT_API_BASE_URL=https://your-domain.com
```

The client posts JSON to `POST /api/chat` in this shape:

```json
{
  "message": "Explain this regex",
  "history": [{"role": "user", "content": "Previous message"}]
}
```

The endpoint may return the assistant text as `message`, `response`, or `text`. Keep the Gemini API key exclusively in the Next.js server environment.

Direct Gemini access can be configured through the local, Git-ignored `lib/config/local_secrets.dart` file or overridden at build time:

```sh
flutter run \
  --dart-define=GEMINI_API_KEY=your_replacement_key \
  --dart-define=GEMINI_MODEL=gemini-3.1-flash-lite
```

When `GEMINI_API_KEY` is present, direct mode takes precedence over `CHAT_API_BASE_URL`. A key compiled into an Android or iOS application can be extracted by users, so restrict the key in Google Cloud, monitor its usage, and prefer the server-backed mode for a public release.
