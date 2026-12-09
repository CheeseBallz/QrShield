# Contributing to QRShield

This project is built by **2 team members**. To avoid Git merge conflicts and let both members work in parallel, ownership is split cleanly by layer.

---

## 1. Team Role Split

| Area | Member 1 — Screens, Camera & UX | Member 2 — Security Logic, API & Storage |
| :--- | :--- | :--- |
| **Main Focus** | User interface, navigation, camera, safe link UX | URL detection, risk scoring, API lookup, data storage |
| **Owned Files** | `lib/main.dart`<br>`lib/screens/scanner_screen.dart`<br>`lib/screens/result_screen.dart`<br>`lib/screens/history_screen.dart` | `lib/models/scan_result.dart`<br>`lib/logic/url_analyzer.dart`<br>`lib/services/history_storage.dart`<br>`lib/config/api_keys.example.dart` |
| **Phase 1 (Chrome MVP)** | Simulated scan input, verdict & rating UI, `url_launcher` warning dialog, history screen UI | URL vs. plain-text detection, 7 local safety checks, 0–100 to 0–10 scoring, in-memory history |
| **Phase 2 (Android Phone)** | Replace paste box with `mobile_scanner`, camera permissions, flashlight toggle | Add `virustotal_service.dart` (`http`) with fallback, upgrade `HistoryStorage` to SQLite (`sqflite`) |
| **Testing & Demo** | Chrome & phone UI testing, sample QR codes, screenshots/demo | Phishing/edge-case URL tests, scoring tuning, unit tests |

> **Shared Contract:** Always discuss changes to `ScanResult` (`lib/models/scan_result.dart`) or `UrlAnalyzer.analyze()` together before editing, since screens depend on them.

---

## 2. Git Workflow

1. **Never push directly to `main`** once both members start working—use a branch per task:
   ```powershell
   # Member 1 example
   git checkout -b feature/ui-scanner

   # Member 2 example
   git checkout -b feature/analyzer-storage
   ```
2. **Pull latest `main` before starting new work:**
   ```powershell
   git checkout main
   git pull origin main
   ```
3. **Run static analysis before committing:**
   ```powershell
   dart analyze
   ```
   Fix any errors or warnings before pushing.
4. **Keep commit messages short and clear:**
   - Good: `Add look-alike domain check to UrlAnalyzer`
   - Good: `Add risky link confirmation dialog in ResultScreen`
   - Avoid: `fixed stuff`

---

## 3. Keeping Secrets Safe

- **Never commit `lib/config/api_keys.dart`** (it is excluded in `.gitignore`).
- Each member should copy `lib/config/api_keys.example.dart` to `lib/config/api_keys.dart` locally and paste their own API key.
- Before pushing, run `git status` to verify `api_keys.dart` does not appear in staged/untracked files.

---

## 4. Coding Guidelines

- **Keep layers separate:** Put UI widgets in `lib/screens/`, security checks in `lib/logic/`, and storage/API code in `lib/services/`.
- **Comment non-obvious logic:** Add a short one-line comment explaining *why* a check or workaround exists so both teammates can understand every file easily.
- **No auto-opening links:** Never call `launchUrl` automatically after scanning—always require a user tap (and confirmation on `Suspicious` or `Dangerous` links).
- **Test in Chrome first:** Run `flutter run -d chrome` for quick UI/logic checks before moving a feature to an Android phone.
