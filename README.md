# AcadEase AI

**An AI-powered desktop application for research paper analysis, text humanization, and future research direction generation.**

AcadEase AI is a desktop application designed to help students and researchers analyze academic papers and explore potential future research directions. It combines a Flutter-based desktop interface with Python processing modules, a FastAPI backend, and locally running large language models through Ollama.

## Features

### 1. Smart Paper Reader
- Upload research papers in PDF format.
- Extract important information, including:
  - Paper title
  - Authors
  - Publication year
  - Abstract
  - Keywords
  - Sections
  - Limitations
  - Research gaps
  - Summary
- Display extracted information through the desktop interface.

### 2. AI Text Humanizer
- Rewrite text using a locally running language model.
- Aim to improve readability, fluency, and sentence variation.
- Preserve the original meaning as much as possible.
- View and copy the generated output.
- Calculate text statistics, including similarity, readability estimates, vocabulary diversity, repetition, and processing speed.

*Note: Generated text and evaluation metrics should be reviewed for factual accuracy, clarity, and meaning preservation.*

### 3. Future Work Generator
- Analyze a research paper to extract its limitations.
- Use the extracted limitations as input for future research generation.
- Generate potential future research directions using a local language model.
- Display the generated suggestions in the desktop application.

## Technology Stack

| Component | Technology |
|---|---|
| Desktop frontend | Flutter, Dart |
| Backend API | Python, FastAPI |
| API server | Uvicorn |
| Data validation | Pydantic |
| PDF processing | Python-based document parsing modules |
| Language model runtime | Ollama |
| Language model | Gemma 3 4B |
| Text analysis | scikit-learn, TF-IDF, cosine similarity |
| API communication | REST API, JSON, multipart file uploads |

## Project Structure

```text
AcadEase_AI/
├── application/
│   ├── lib/
│   │   ├── pages/
│   │   │   ├── document_parser_page.dart
│   │   │   ├── humaniser_page.dart
│   │   │   └── future_work_page.dart
│   │   └── ...
│   ├── pubspec.yaml
│   └── README.md
│
├── backend/
│   ├── main.py
│   ├── config.py
│   ├── routes/
│   └── services/
│
├── module1/
│   ├── main.py
│   ├── pdf_reader.py
│   ├── title_extractor.py
│   ├── abstract_extractor.py
│   ├── author_extractor.py
│   ├── year_extractor.py
│   ├── keyword_extractor.py
│   ├── section_extractor.py
│   ├── limitation_extractor.py
│   ├── summary_generator.py
│   └── ...
│
├── module2/
│   └── humanizer_core.py
│
├── module3/
│   └── future_work_generator.py
│
├── projectenv/
└── README.md
```

*The tree above illustrates the main project components. Individual files and folders may vary depending on your current project version.*

## System Architecture

The application follows a frontend-backend architecture.

```text
Flutter Desktop Application
           |
           | HTTP Requests
           v
       FastAPI Backend
           |
           ├── POST /api/parser
           |        |
           |        v
           |     Module 1
           |   Paper Parser
           |
           ├── POST /api/humanizer
           |        |
           |        v
           |     Module 2
           |  Text Humanizer
           |
           └── POST /api/future-work
                    |
                    v
                 Module 3
           Future Work Generator
                    |
                    v
              Ollama / Gemma
```

The Flutter application communicates with the FastAPI backend over HTTP. The backend invokes the corresponding Python module and returns the result to the frontend.

The future-work workflow is intended to run sequentially: the selected PDF is processed first, and the resulting limitations are then used to generate future research suggestions.

## Prerequisites

Install the following software before running the project:

- **Python 3.11**
- **Flutter SDK** with Windows desktop development support
- **Git**
- **Ollama**
- A compatible Windows development environment

The Gemma 3 4B model requires sufficient memory and storage. Actual generation speed depends on your hardware.

## Installation and Setup

### 1. Clone the repository

```bash
git clone https://github.com/ADITYA9571/Aditya-AI.git
cd AcadEase_AI
```

Replace the repository URL if the project is hosted in a different repository.

### 2. Create and activate a Python virtual environment

From the project root:

```bash
python -m venv projectenv
```

Activate it on Windows:

```powershell
.\projectenv\Scripts\Activate.ps1
```

If you use Command Prompt instead:

```bat
projectenv\Scripts\activate.bat
```

### 3. Install Python dependencies

Install the dependencies required by your backend and modules.

If a root-level `requirements.txt` is available:

```bash
pip install -r requirements.txt
```

Ensure that the dependency list includes the libraries actually used by the project, such as FastAPI, Uvicorn, Pydantic, Ollama, and scikit-learn.

### 4. Install Ollama and download the model

Install Ollama from its official website:

https://ollama.com/

Download the model used by the project:

```bash
ollama pull gemma3:4b
```

Verify that it is installed:

```bash
ollama list
```

Make sure the model tag matches the value configured in your Python modules.

### 5. Set up the Flutter application

Open a terminal in the `application/` directory:

```bash
cd application
flutter pub get
```

Check the project for static analysis issues:

```bash
flutter analyze
```

## Running the Application

The backend and frontend run separately during development.

### Terminal 1: Start the FastAPI backend

From the project root, activate the virtual environment and run:

```bash
uvicorn backend.main:app --reload
```

The API should be available at:

```text
http://127.0.0.1:8000
```

Interactive API documentation:

```text
http://127.0.0.1:8000/docs
```

Health check:

```text
http://127.0.0.1:8000/health
```

### Terminal 2: Start the Flutter desktop application

From the `application/` directory:

```bash
flutter run -d windows
```

The desktop application can now send requests to the local backend.

**Important:** Ollama must be running, and the configured model must be available for the humanizer and future-work generation features.

## API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Backend root endpoint |
| GET | `/health` | Health check |
| POST | `/api/parser` | Upload and analyze a PDF |
| POST | `/api/humanizer` | Humanize submitted text |
| POST | `/api/future-work` | Generate future research directions |

The parser endpoint accepts a PDF upload. The humanizer accepts a JSON request containing the input text and generation settings. The future-work endpoint invokes the configured Python generator.

For exact request schemas and response formats, refer to the FastAPI documentation at `/docs`.

## Future Work Generation Workflow

1. The user selects a research paper PDF in the Flutter application.
2. Flutter uploads the PDF to `/api/parser`.
3. The backend invokes Module 1 to analyze the paper.
4. The extracted limitations are made available to Module 3.
5. Flutter sends a request to `/api/future-work`.
6. Module 3 reads the limitations and invokes Ollama.
7. The generated suggestions are returned through FastAPI and displayed in the application.

The limitations input must correspond to the paper currently being analyzed. If a shared output file is used, ensure it is updated before generation begins to prevent stale results.

## Error Handling

The application should account for common failures, including:

- Backend server not running.
- Invalid or unreadable PDF files.
- Missing input or output files.
- Ollama unavailable or the model not installed.
- Model generation taking too long.
- Invalid API requests or unexpected responses.

Check the FastAPI terminal and the `/docs` interface when troubleshooting backend errors.

## Building the Windows Application

To build the Flutter desktop executable, run from the `application/` directory:

```bash
flutter build windows
```

The generated Windows build is typically located under:

```text
application/build/windows/x64/runner/Release/
```

**Important:** Building Flutter alone does not package the Python backend, its dependencies, the Ollama runtime, or the Gemma model. A distributable version requires an additional packaging and startup strategy for these components. The target computer must also meet the model's runtime requirements.

## Current Scope and Limitations

- PDF extraction accuracy depends on the document's structure and text quality.
- Title, author, and section extraction may require improvements for differently formatted papers.
- Language-model outputs may contain inaccuracies and require human review.
- Text similarity and readability calculations are approximate indicators, not proof of semantic equivalence or writing quality.
- Local inference performance depends on available CPU, RAM, and GPU resources.
- Future-work suggestions are proposed research directions, not validated scientific findings.

## Future Improvements

- Improve PDF parsing across different academic paper formats.
- Improve extraction of research gaps and limitations.
- Strengthen meaning-preservation checks for text rewriting.
- Improve future-work generation using more structured paper context.
- Add progress indicators and more detailed error reporting.
- Package the backend and provide automated startup for Windows.
- Add automated tests for the Python modules and API endpoints.

## License

Choose and add a suitable open-source license before distributing this project publicly. Until a license is included, do not assume that others have permission to redistribute or modify the code.

## Author

**Aditya Mohan Jha**

GitHub: https://github.com/ADITYA9571/Aditya-AI
