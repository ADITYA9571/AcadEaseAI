# AcadEase AI — Desktop Application

The Flutter desktop interface for **AcadEase AI**, an AI-powered research assistant designed to help users analyze academic papers, humanize text, and explore potential future research directions.

This application provides a Windows desktop interface and communicates with a locally running FastAPI backend to process user inputs and display results.

## Features

### 1. Smart Paper Reader
- Select and upload research papers in PDF format.
- View extracted paper information, including title, authors, publication year, abstract, and keywords.
- Explore extracted sections, limitations, research gaps, and summaries through the interface.

### 2. AI Text Humanizer
- Enter text for AI-powered rewriting.
- View the generated output in the application.
- Review text-analysis metrics.
- Copy the generated text to the clipboard.

### 3. Future Work Generator
- Select a research paper for analysis.
- Generate potential future research directions based on the paper's limitations.
- View the generated suggestions in the application.

## Technology Stack

- **Flutter** — desktop application framework.
- **Dart** — application programming language.
- **HTTP** — communication with the backend API.
- **File Picker** — selecting PDF documents.
- **Flutter Clipboard API** — copying generated text.

## Prerequisites

Before running the desktop application, install:

- Flutter SDK with Windows desktop support.
- Git.
- Visual Studio with the **Desktop development with C++** workload.
- A running AcadEase AI backend.

The backend and any required local AI services must be configured separately. Refer to the root [`README.md`](../README.md) for the complete project setup instructions.

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/ADITYA9571/ResearchGap_AI.git
cd ResearchGap_AI
```

### 2. Navigate to the application directory

```bash
cd application
```

### 3. Install Flutter dependencies

```bash
flutter pub get
```

### 4. Check the application

Run Flutter's static analyzer:

```bash
flutter analyze
```

### 5. Launch the Windows application

Make sure the backend is running, then execute:

```bash
flutter run -d windows
```

The desktop application should launch and connect to the backend configured in the application.

## Building for Windows

To create a release build, run the following command from the `application/` directory:

```bash
flutter build windows --release
```

The release files are typically generated in:

```text
build/windows/x64/runner/Release/
```

The generated executable runs the Flutter frontend. It does not automatically bundle the Python backend, its dependencies, or the local language model. Those components must be made available separately unless a complete installer and packaging workflow is implemented.

## Project Structure

```text
application/
├── lib/
│   ├── main.dart
│   └── pages/
│       ├── document_parser_page.dart
│       ├── humaniser_page.dart
│       └── future_work_page.dart
├── windows/
├── test/
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
└── README.md
```

This is an overview of the main application files; the exact structure may change as the project evolves.

## Backend Connection

The desktop application communicates with the FastAPI backend using HTTP requests.

The development backend address is:

```text
http://127.0.0.1:8000
```

If the backend address changes, update the corresponding API configuration in the Flutter application.

Available backend operations include paper parsing, text humanization, and future-work generation. See the root README for endpoint details and backend startup instructions.

## Troubleshooting

**The application cannot connect to the backend**
- Confirm that the backend is running.
- Check the configured API base URL.
- Inspect the backend terminal for errors.

**Flutter dependencies fail to resolve**
- Run `flutter pub get` again.
- Confirm that your Flutter SDK is installed and available in the terminal.

**The Windows build fails**
- Run `flutter doctor`.
- Verify that Visual Studio's Desktop development with C++ workload is installed.
- Run `flutter clean`, followed by `flutter pub get`, and retry the build if necessary.

**AI features fail or take a long time**
- Check that the backend and required AI services are available.
- Allow additional time for local model inference, depending on your hardware.

## Related Documentation

- [Root project README](../README.md) — full project architecture, backend setup, Python modules, AI model configuration, and API documentation.

---

**AcadEase AI — a desktop interface for smarter research workflows.**