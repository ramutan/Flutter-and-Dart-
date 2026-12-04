# Flutter Calculator
 
A simple black and white calculator app built with Flutter and Dart, with the name **Prince Ram** displayed at the top.

**Author:** Prince Ram Roydlikent F. Igna
**Program:** BSIT-GD
**Activity:** Flutter Installation and Basic Flutter Program

---
 
## Features

- Addition, subtraction, multiplication and division (`+`, `−`, `×`, `÷`)
- Percent (`%`) and sign toggle (`±`)
- Decimal point support
- Backspace (`⌫`) and clear (`C`)
- Shows the previous operation above the result
- "Error" message on division by zero
- Black and white theme with circular buttons

## Tech Stack
 
| Tool | Version |
|---|---|
| Flutter | 3.50.1 (stable) |
| Dart | 3.14.0 |
| Editor | Visual Studio Code |

## Project Structure
 
```
Flutter-and-Dart-/
├── lib/
│   └── main.dart      # Calculator app (all code)
├── android/ ios/ web/ windows/ linux/ macos/
├── test/
├── pubspec.yaml
└── README.md
```

## Getting Started
 
### Prerequisites
 
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and added to the system PATH
- Android Studio (for the Android SDK and emulator)
- Visual Studio Code with the **Flutter** and **Dart** extensions
 
Check your setup:

```bash
flutter doctor
```

### Run the app
 
```bash
# 1. Clone the repository
git clone <your-repository-link>
cd Flutter-and-Dart-
 
# 2. Get the dependencies
flutter pub get
 
# 3. Check for connected devices or emulators
flutter devices
 
# 4. Run
flutter run
```

To run on a specific device, add `-d`, for example `flutter run -d windows` or `flutter run -d chrome`.