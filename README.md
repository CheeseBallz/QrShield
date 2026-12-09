# QRShield

**QRShield** is a Flutter app that inspects QR code content before opening any link. It separates plain text from URLs, runs local safety checks, displays a **0–10 risk rating** (**Safe**, **Suspicious**, or **Dangerous**) with plain-language reasons, and asks for confirmation before opening risky links.

---

## Current Stage (Chrome Test Mode)

Right now, QRShield is configured to run in **Google Chrome** so you can test all analysis and UI flows without a physical phone:

- **Simulated QR Scanner:** Paste any URL or plain text and click **Scan** (`lib/screens/scanner_screen.dart`).
- **URL Detection & Local Checks (`lib/logic/url_analyzer.dart`):**
  1. Missing HTTPS encryption (`+25`)
  2. Raw IP address host (`+30`)
  3. `@` symbol obscuring the destination (`+25`)
  4. Punycode (`xn--`) homograph domains (`+30`)
  5. Known URL shorteners (`+20`)
  6. Look-alike brand domains (`+35`)
  7. Suspicious keywords such as `login`, `verify`, `password` (`+15`)
  - Scores are capped at `100` and converted to a `0–10` rating (`0–2` Safe, `3–5` Suspicious, `6–10` Dangerous).
- **Safe Link Opening (`url_launcher`):** Links are never opened automatically; `Suspicious` and `Dangerous` links require explicit confirmation (`lib/screens/result_screen.dart`).
- **Session History:** Saved in memory during your browser session (`lib/services/history_storage.dart`, `lib/screens/history_screen.dart`).

### Planned Phone-Only Features (Next Phase)
These features require an Android phone/emulator and will be enabled next:
- **Live Camera QR Scanning** (`mobile_scanner`)
- **VirusTotal Second-Opinion Lookup** (`http`, deferred because browsers block direct API calls via CORS)
- **Persistent SQLite History** (`sqflite` + `path`)

---

## Project Structure

```text
lib/
├── main.dart                     # App entry point (QRShieldApp)
├── config/
│   ├── api_keys.example.dart     # Template for local VirusTotal API key
│   └── api_keys.dart             # Gitignored file for your local API key
├── models/
│   └── scan_result.dart          # ScanResult model and RiskLevel enum
├── logic/
│   └── url_analyzer.dart         # URL detection and 7 local safety checks
├── services/
│   └── history_storage.dart      # In-memory scan history (SQLite later)
└── screens/
    ├── scanner_screen.dart       # QR input screen (swappable with camera later)
    ├── result_screen.dart        # Verdict, rating, reasons, and safe link open
    └── history_screen.dart       # List of scans from the current session
```

---

## Getting Started

### 1. Install Dependencies
```powershell
flutter pub get
```

### 2. Set Up Your Local API Key (for the VirusTotal step)
Copy `lib/config/api_keys.example.dart` to `lib/config/api_keys.dart` and add your VirusTotal API key.
> `lib/config/api_keys.dart` is listed in `.gitignore` so your key is never pushed to Git.

### 3. Run in Chrome
```powershell
flutter run -d chrome
```

### 4. Check Code Quality
```powershell
dart analyze
```

---

## Team

Built as a 2-member project. See [CONTRIBUTING.md](CONTRIBUTING.md) for the role split, Git branch workflow, and coding guidelines.
