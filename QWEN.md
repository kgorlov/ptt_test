# Project Context for Qwen Code

## Project Overview

This repository contains two main components:

1. **radio2** - An existing Android walkie-talkie application built with Kotlin for the WalkieFleet server.
2. **ptt_test** - A new walkie-talkie application being developed with Flutter as a test implementation.

The goal is to create a Flutter-based walkie-talkie application that implements the WalkieFleet protocol, similar to the existing Kotlin application in the `radio2` directory.

## Project Structure

```
ptt_test/
├── .dart_tool/              # Dart tooling files
├── android/                 # Android-specific code
├── doc/                     # Documentation (WalkieFleet API manual)
├── ios/                     # iOS-specific code
├── lib/                     # Flutter application source code
│   ├── main.dart            # Entry point
│   └── presentation/        # UI components
│       └── call_page.dart   # Main call page
├── linux/                   # Linux-specific code
├── radio2/                  # Original Kotlin Android app
├── test/                    # Flutter tests
├── web/                     # Web-specific code
├── pubspec.yaml             # Flutter project configuration
└── README.md                # Project description
```

## Technologies

### Main Technologies
- **Flutter** - UI toolkit for building natively compiled applications for mobile, web, and desktop
- **Dart** - Programming language used for Flutter development
- **WalkieFleet Protocol** - WebSocket-based protocol for PTT (Push-to-Talk) communication

### Dependencies
- Flutter SDK (version 3.8.1 or higher)
- cupertino_icons (^1.0.8)
- flutter_lints (^5.0.0) for code analysis

## Project Type

This is a **Flutter mobile application project** for creating a walkie-talkie application that implements the WalkieFleet protocol.

## Building and Running

### Prerequisites
- Flutter SDK installed
- Android Studio or other IDE with Flutter support
- Android/iOS device or emulator for testing

### Building and Running the Flutter App
```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Build for release
flutter build
```

### Testing
```bash
# Run tests
flutter test
```

### Code Analysis
```bash
# Analyze code for issues
flutter analyze
```

## Development Conventions

### Code Style
- Follow Dart style guide
- Use flutter_lints package for linting rules
- Widget naming should be descriptive (e.g., CallPage)
- Use const constructors where possible for better performance

### Project Structure
- Business logic should be separated from UI components
- UI components should be in the `presentation` directory
- Tests should be in the `test` directory
- Reusable components should be properly organized

### Git Workflow
- Commit messages should be descriptive
- Feature branches should be used for new functionality
- Pull requests should be reviewed before merging

## WalkieFleet Protocol

The WalkieFleet protocol uses WebSocket for real-time communication and JSON for message encoding. Key aspects:

- Connection established over WebSocket protocol
- Data messages are encoded in JSON format
- Requires a Third-Party Connection license on the server
- Uses SERVER_CONFIG and DEVICE_CONFIG messages for login routine
- Supports voice communication via RTP on specified UDP ports

Documentation is available in the `doc/` directory:
- `WalkieFleet API Manual 1.3.2.md`
- `WalkieFleet-API-Manual-1.3.2.txt`

## Reference Implementation

The `radio2/` directory contains the original Kotlin implementation of the WalkieFleet client application. This can be used as a reference for:

- Protocol implementation details
- UI design patterns
- Feature set and functionality

## Current Status

The Flutter application is in early development with:
- Basic app structure with a main page
- Simple call page UI with a button
- No actual protocol implementation yet

## Next Steps

1. Implement WebSocket connection to WalkieFleet server
2. Handle SERVER_CONFIG and DEVICE_CONFIG message exchange
3. Implement voice communication features
4. Add user authentication
5. Implement group and individual calling features