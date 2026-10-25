import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class FutureWorkPage extends StatefulWidget {
  const FutureWorkPage({super.key});

  @override
  State<FutureWorkPage> createState() => _FutureWorkPageState();
}

class _FutureWorkPageState extends State<FutureWorkPage> {
  PlatformFile? selectedFile;

  bool isGenerating = false;
  String? errorMessage;
  String? futureWork;
  double? generationTime;

  // Use the same API address as your other working pages.
  static const String apiBaseUrl = 'http://127.0.0.1:8000';

  Future<void> _pickFile() async {
    if (isGenerating) return;

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (file != null && mounted) {
        setState(() {
          selectedFile = file;
          futureWork = null;
          generationTime = null;
          errorMessage = null;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Unable to select the PDF: $e';
      });
    }
  }

  Future<void> _generateFutureWork() async {
    if (selectedFile == null) {
      setState(() {
        errorMessage = 'Please select a research paper PDF first.';
      });
      return;
    }

    final filePath = selectedFile!.path;

    if (filePath == null || filePath.isEmpty) {
      setState(() {
        errorMessage = 'The selected file path is unavailable. Please select the PDF again.';
      });
      return;
    }

    setState(() {
      isGenerating = true;
      errorMessage = null;
      futureWork = null;
      generationTime = null;
    });

    try {
      // STEP 1: Parse the selected PDF.
      // This should update Module 1's limitations output.
      final parserRequest = http.MultipartRequest(
        'POST',
        Uri.parse('$apiBaseUrl/api/parser'),
      );

      parserRequest.files.add(
        await http.MultipartFile.fromPath(
          'file',
          filePath,
          filename: selectedFile!.name,
        ),
      );

      final parserStreamResponse = await parserRequest.send().timeout(
        const Duration(minutes: 10),
      );

      final parserResponse = await http.Response.fromStream(
        parserStreamResponse,
      );

      final parserBody = jsonDecode(parserResponse.body);

      if (parserResponse.statusCode < 200 || parserResponse.statusCode >= 300) {
        throw Exception(
          parserBody is Map
              ? (parserBody['detail'] ?? 'PDF parsing failed.')
              : 'PDF parsing failed.',
        );
      }

      if (parserBody is! Map || parserBody['status'] != 'success') {
        throw Exception('The PDF parser did not return a successful result.');
      }

      // STEP 2: Generate future-work suggestions using the parsed paper.
      final futureResponse = await http
          .post(
            Uri.parse('$apiBaseUrl/api/future-work'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({}),
          )
          .timeout(const Duration(minutes: 10));

      final futureBody = jsonDecode(futureResponse.body);

      if (futureResponse.statusCode < 200 || futureResponse.statusCode >= 300) {
        throw Exception(
          futureBody is Map
              ? (futureBody['detail'] ?? 'Future-work generation failed.')
              : 'Future-work generation failed.',
        );
      }

      if (futureBody is! Map || futureBody['status'] != 'success') {
        throw Exception(
          'The future-work generator returned an unsuccessful response.',
        );
      }

      final data = futureBody['data'];

      if (data is! Map) {
        throw Exception('The server returned an unexpected response format.');
      }

      final generatedText = data['future_work'];

      if (generatedText == null || generatedText.toString().trim().isEmpty) {
        throw Exception('No future-work suggestions were generated.');
      }

      if (!mounted) return;

      setState(() {
        futureWork = generatedText.toString();
        final time = data['generation_time'];
        generationTime = time is num ? time.toDouble() : null;
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        errorMessage =
            'Cannot connect to the backend. Make sure FastAPI is running at $apiBaseUrl.';
      });
    } on FormatException {
      if (!mounted) return;
      setState(() {
        errorMessage = 'The server returned an invalid response.';
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Something went wrong: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF101522),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF34304F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, color: Color(0xFFA78BFA), size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Generated Future Research Directions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          if (generationTime != null) ...[
            const SizedBox(height: 10),
            Text(
              'Generation time: ${generationTime!.toStringAsFixed(2)} seconds',
              style: const TextStyle(color: Color(0xFF9299AC), fontSize: 12),
            ),
          ],
          const SizedBox(height: 20),
          SelectableText(
            futureWork ?? '',
            style: const TextStyle(
              color: Color(0xFFD6D9E4),
              fontSize: 14,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {
                final text = futureWork;
                if (text == null || text.isEmpty) return;

                // Copy generated suggestions to the clipboard.
                // Clipboard support is provided by Flutter services.
                _copyFutureWork(text);
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copy results'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFA78BFA),
                side: const BorderSide(color: Color(0xFF514477)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copyFutureWork(String text) async {
    await Clipboard.setData(ClipboardData(text: text));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Future-work suggestions copied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080B14),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FUTURE WORK GENERATOR',
                  style: TextStyle(
                    color: Color(0xFFA78BFA),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Generate Future Research Directions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Upload a research paper to generate potential future research directions from its limitations.',
                  style: TextStyle(
                    color: Color(0xFF9299AC),
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 32),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF101522),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFF34304F)),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_outlined,
                        color: Color(0xFFA78BFA),
                        size: 56,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        selectedFile?.name ?? 'Upload your research paper',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Select a PDF document from your device.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF9299AC),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: isGenerating ? null : _pickFile,
                        icon: const Icon(Icons.folder_open),
                        label: Text(
                          selectedFile == null ? 'Choose PDF' : 'Change PDF',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C5CFF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'PDF files only',
                        style: TextStyle(
                          color: Color(0xFF737D91),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isGenerating ? null : _generateFutureWork,
                    icon: isGenerating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      isGenerating
                          ? 'Analyzing paper and generating...'
                          : 'Generate Future Work',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C5CFF),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFF39304F),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                if (isGenerating) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Step 1: Extracting paper limitations\n'
                    'Step 2: Generating future research suggestions with the local LLM\n\n'
                    'This may take several minutes.',
                    style: TextStyle(
                      color: Color(0xFF9299AC),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ],

                if (errorMessage != null) ...[
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF321D29),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF74364D)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFFF8A9B),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: Color(0xFFFFB6C1),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (futureWork != null) ...[
                  const SizedBox(height: 28),
                  _buildResultCard(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
