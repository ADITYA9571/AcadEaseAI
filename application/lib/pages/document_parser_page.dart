import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class MyPapersPage extends StatefulWidget {
  const MyPapersPage({super.key});
  @override
  State<MyPapersPage> createState() => _MyPapersPageState();
}

class _MyPapersPageState extends State<MyPapersPage> {
  static const String apiBaseUrl = 'http://127.0.0.1:8000';
  PlatformFile? selectedFile;
  bool isAnalyzing = false;
  String? errorMessage;
  Map<String, dynamic>? paperData;
  int? selectedFileSizeBytes;

  Future<void> pickPDF() async {
    if (isAnalyzing) return;

    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (!mounted || file == null) return;

      final path = file.path;
      if (path == null || path.isEmpty) {
        setState(() {
          errorMessage = 'The selected PDF does not have a readable file path.';
        });
        return;
      }

      final pdfFile = File(path);
      if (!await pdfFile.exists()) {
        setState(() {
          errorMessage = 'The selected PDF could not be found on this device.';
        });
        return;
      }

      final fileSize = await pdfFile.length();
      if (fileSize == 0) {
        setState(() {
          errorMessage =
              'The selected PDF is empty. Please choose another file.';
        });
        return;
      }

      setState(() {
        selectedFile = file;
        selectedFileSizeBytes = fileSize;
        errorMessage = null;
        paperData = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Could not select the PDF: ${_cleanError(e)}';
      });
    }
  }

  Future<void> analyzePDF() async {
    final file = selectedFile;
    if (file == null || isAnalyzing) return;
    final path = file.path;
    if (path == null || path.isEmpty) {
      setState(() {
        errorMessage =
            'Could not read the selected PDF file. Please select it again.';
      });
      return;
    }

    setState(() {
      isAnalyzing = true;
      errorMessage = null;
      paperData = null;
    });

    try {
      final pdfFile = File(path);
      if (!await pdfFile.exists()) {
        throw Exception(
          'The selected PDF no longer exists. Please select it again.',
        );
      }

      final uri = Uri.parse('$apiBaseUrl/api/parser');
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath('file', path, filename: file.name),
      );

      final streamedResponse = await request.send().timeout(
        const Duration(minutes: 5),
      );
      final response = await http.Response.fromStream(streamedResponse);

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        throw Exception(
          'The backend returned an unreadable response (HTTP ${response.statusCode}).',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        final detail = decoded is Map ? decoded['detail']?.toString() : null;
        throw Exception(
          detail ?? 'PDF analysis failed (HTTP ${response.statusCode}).',
        );
      }

      if (decoded is! Map || decoded['data'] is! Map) {
        throw Exception(
          'The backend response did not contain the expected analysis data.',
        );
      }

      if (!mounted) return;
      setState(() {
        paperData = Map<String, dynamic>.from(decoded['data'] as Map);
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        errorMessage =
            'Could not connect to the backend. Make sure the FastAPI server is running at $apiBaseUrl.';
      });
    } on HttpException catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = 'Upload failed: ${_cleanError(e)}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = _cleanError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          isAnalyzing = false;
        });
      }
    }
  }

  void removeFile() {
    if (isAnalyzing) return;
    setState(() {
      selectedFile = null;
      selectedFileSizeBytes = null;
      paperData = null;
      errorMessage = null;
    });
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst(RegExp(r'^(Exception|Error):\s*'), '');
  }

  @override
  Widget build(BuildContext context) {
    final file = selectedFile;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 45),
          const Text(
            'Document Parser',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Extract details from your research papers.',
            style: TextStyle(color: Color(0xFF9299AC), fontSize: 16),
          ),
          const SizedBox(height: 35),
          if (file == null) _buildUploadArea() else _buildPaperCard(file),
          if (errorMessage != null) ...[
            const SizedBox(height: 20),
            _messageCard(errorMessage!, isError: true),
          ],
          if (isAnalyzing) ...[
            const SizedBox(height: 24),
            const LinearProgressIndicator(
              color: Color(0xFF7658F5),
              backgroundColor: Color(0xFF252B3D),
            ),
            const SizedBox(height: 12),
            const Text(
              'Analyzing your research paper. This may take a few minutes...',
              style: TextStyle(color: Color(0xFF9299AC)),
            ),
          ],
          if (paperData != null) ...[
            const SizedBox(height: 32),
            _buildResults(),
          ],
        ],
      ),
    );
  }

  Widget _buildUploadArea() {
    return GestureDetector(
      onTap: isAnalyzing ? null : pickPDF,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 280),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF111625),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF343B52), width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              size: 65,
              color: Color(0xFF9B7CFF),
            ),
            const SizedBox(height: 20),
            const Text(
              'Upload a research paper',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Select a PDF file from your computer',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9299AC), fontSize: 15),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isAnalyzing ? null : pickPDF,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7658F5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Choose PDF',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaperCard(PlatformFile file) {
    final sizeBytes = selectedFileSizeBytes;
    final sizeLabel = sizeBytes == null
        ? 'Size unavailable'
        : '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF252B3D)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.picture_as_pdf, color: Color(0xFFFF5C7A), size: 42),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  file.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sizeLabel,
                  style: const TextStyle(
                    color: Color(0xFF9299AC),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isAnalyzing ? 'Analysis in progress' : 'Ready for analysis',
                  style: TextStyle(
                    color: isAnalyzing
                        ? const Color(0xFFFFC857)
                        : const Color(0xFF2DE58B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    ElevatedButton.icon(
                      onPressed: isAnalyzing ? null : analyzePDF,
                      icon: const Icon(Icons.analytics_outlined),
                      label: Text(
                        isAnalyzing ? 'Analyzing...' : 'Analyze Paper',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7658F5),
                        foregroundColor: Colors.white,
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: isAnalyzing ? null : pickPDF,
                      icon: const Icon(Icons.swap_horiz),
                      label: const Text('Choose another'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFBEC4D4),
                        side: const BorderSide(color: Color(0xFF343B52)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isAnalyzing ? null : removeFile,
            tooltip: 'Remove paper',
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFF5C7A)),
          ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final data = paperData;
    if (data == null) return const SizedBox.shrink();

    const fields = <String, String>{
      'title': 'Title',
      'authors': 'Authors',
      'year': 'Publication Year',
      'abstract': 'Abstract',
      'keywords': 'Keywords',
      'sections': 'Paper Sections',
      'limitations': 'Limitations',
      'research_gaps': 'Research Gaps',
      'summary': 'Summary',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Analysis Results',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Expand a section to view the extracted information.',
          style: TextStyle(color: Color(0xFF9299AC)),
        ),
        const SizedBox(height: 20),
        ...fields.entries.map((entry) {
          final value = data[entry.key];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: const Color(0xFF111625),
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFF252B3D)),
              ),
              child: ExpansionTile(
                collapsedIconColor: const Color(0xFF9B7CFF),
                iconColor: const Color(0xFF9B7CFF),
                title: Text(
                  entry.value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SelectableText(
                      _formatValue(value),
                      style: const TextStyle(
                        color: Color(0xFFBEC4D4),
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        if (data['parsing_time'] != null || data['total_time'] != null) ...[
          const SizedBox(height: 8),
          Text(
            [
              if (data['parsing_time'] != null)
                'Parsing time: ${data['parsing_time']}',
              if (data['total_time'] != null)
                'Total time: ${data['total_time']}',
            ].join('  •  '),
            style: const TextStyle(color: Color(0xFF9299AC), fontSize: 12),
          ),
        ],
      ],
    );
  }

  String _formatValue(dynamic value) {
    if (value == null) return 'No data available';

    if (value is String) {
      final trimmed = value.trim();
      return trimmed.isEmpty ? 'No data available' : trimmed;
    }

    if (value is List) {
      if (value.isEmpty) return 'No data available';
      return value
          .map((item) {
            if (item is Map) {
              return item.entries
                  .map((entry) => '${entry.key}: ${entry.value}')
                  .join('\n');
            }
            return item.toString();
          })
          .join('\n\n');
    }

    if (value is Map) {
      if (value.isEmpty) return 'No data available';
      return value.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n\n');
    }

    return value.toString();
  }

  Widget _messageCard(String message, {required bool isError}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isError ? const Color(0xFFFF5C7A) : const Color(0xFF2DE58B),
        ),
      ),
      child: SelectableText(
        message,
        style: TextStyle(
          color: isError ? const Color(0xFFFF8A9D) : const Color(0xFF2DE58B),
        ),
      ),
    );
  }
}
