# GuruAI Frontend 🚀

GuruAI Frontend is a Flutter mobile application built for educators to browse curricula, manage learning chapters, and generate teaching modules using AI assistance.

---

## 📌 Prerequisites

Before getting started, make sure you have the following installed on your machine:

- [Git](https://git-scm.com/)
- [Dart SDK](https://dart.dev/get-dart)
- [FVM (Flutter Version Management)](https://fvm.app/)
- [VS Code](https://code.visualstudio.com/) or [Android Studio](https://developer.android.com/studio)

---

## 🛠️ Setup Guide for Developers / Cloners

Follow these steps to clone, configure FVM, and run the project locally.

### 1. Install FVM Globally (if not already installed)

Install FVM using Dart CLI:
```bash
dart pub global activate fvm
```

Ensure your global pub cache bin path is added to your system environment variables (`PATH`).

---

### 2. Clone the Repository

```bash
git clone https://github.com/GuruAI-app/GuruAI-frontend.git
cd guruai_frontend
```

---

### 3. Install and Use Project Flutter Version via FVM

This project is configured to use the Flutter **`stable`** channel. Install and bind the SDK version specified in `.fvmrc`:

```bash
fvm install
fvm use stable
```

---

### 4. Install Dependencies

Fetch all required Dart and Flutter packages:

```bash
fvm flutter pub get
```

---

## 💻 IDE Integration

### VS Code
The workspace includes pre-configured [`.vscode/settings.json`](.vscode/settings.json) pointing to the local FVM Flutter SDK:
```json
{
  "dart.flutterSdkPath": ".fvm/flutter_sdk"
}
```
Select the FVM SDK when prompted by the Flutter/Dart extension in VS Code.

### Android Studio / IntelliJ
1. Open **Settings / Preferences** (`Ctrl + Alt + S` or `Cmd + ,`).
2. Go to **Languages & Frameworks** &rarr; **Flutter**.
3. Set the **Flutter SDK path** to:
   - `<project_root>/.fvm/flutter_sdk` (or your local FVM cache path e.g. `~/.fvm/versions/stable`).

---

## 🏃 Running the Application

List available target devices:
```bash
fvm flutter devices
```

Run the application on an emulator or connected device:
```bash
fvm flutter run
```

---

## 🧪 Code Quality & Testing

### Static Code Analysis
Run Flutter static analysis to check for errors or lint issues:
```bash
fvm flutter analyze
```

### Unit & Widget Tests
Run the test suite:
```bash
fvm flutter test
```

---

## 📂 Project Structure

```text
guruai_frontend/
├── .fvm/                    # FVM configuration and local SDK link
├── .vscode/                 # IDE workspace settings for FVM
├── assets/
│   └── images/              # SVG & PNG design assets
├── lib/
│   ├── curriculum/          # Curriculum list pages & features
│   ├── widgets/
│   │   ├── app/             # MainAppBar & app-wide bars
│   │   └── navigation/      # MainBottomNav & navigation widgets
│   └── main.dart            # Application entry point & theme tokens
├── test/                    # Widget & unit test suite
├── .fvmrc                   # Project FVM version configuration
├── pubspec.yaml             # Project dependencies & asset declarations
└── README.md
```
