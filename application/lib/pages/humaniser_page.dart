import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';

class HumaniserPage extends StatefulWidget {
  const HumaniserPage({super.key});

  @override
  State<HumaniserPage> createState() => _HumaniserPageState();
}

class _HumaniserPageState extends State<HumaniserPage> {
  static const String apiBaseUrl = 'http://127.0.0.1:8000';

  final TextEditingController inputController = TextEditingController();

  String humanisedText = '';
  String? errorMessage;
  bool isHumanising = false;

  Future<void> humaniseText() async {
    final input = inputController.text.trim();

    if (input.isEmpty) {
      setState(() {
        humanisedText = '';
        errorMessage = 'Please enter some text to humanise.';
      });
      return;
    }

    if (isHumanising) return;

    setState(() {
      isHumanising = true;
      humanisedText = '';
      errorMessage = null;
    });

    try {
      final uri = Uri.parse('$apiBaseUrl/api/humanizer');
      final response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'text': input,
              'temperature': 0.85,
              'top_k': 70,
              'top_p': 0.85,
              'num_predict': 5000,
            }),
          )
          .timeout(const Duration(minutes: 10));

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
          detail ?? 'Text humanisation failed (HTTP ${response.statusCode}).',
        );
      }

      if (decoded is! Map) {
        throw Exception('The backend returned an unexpected response.');
      }

      final dynamic responseData = decoded['data'];
      if (responseData is! Map) {
        throw Exception('The backend response did not contain humaniser data.');
      }

      final dynamic output = responseData['humanized_text'];
      if (output == null || output.toString().trim().isEmpty) {
        throw Exception('The model returned empty text. Please try again.');
      }

      if (!mounted) return;
      setState(() {
        humanisedText = output.toString().trim();
      });
    } on SocketException {
      if (!mounted) return;
      setState(() {
        errorMessage =
            'Could not connect to the backend. Make sure FastAPI is running at $apiBaseUrl.';
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        errorMessage = 'The request took too long. Check that the backend and Ollama model are running, then try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = _cleanError(e);
      });
    } finally {
      if (mounted) {
        setState(() {
          isHumanising = false;
        });
      }
    }
  }

  String _cleanError(Object error) {
    return error.toString().replaceFirst(RegExp(r'^(Exception|Error):\s*'), '');
  }

  Future<void> copyOutput() async {
    if (humanisedText.isEmpty) return;

    await Clipboard.setData(ClipboardData(text: humanisedText));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Humanised text copied to clipboard.')),
    );
  }

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(50, 55, 50, 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AI TOOL',
            style: TextStyle(
              color: Color(0xFF9B7CFF),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'AI Humaniser',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Rewrite text to make it sound more natural and human.',
            style: TextStyle(color: Color(0xFF9299AC), fontSize: 15),
          ),
          const SizedBox(height: 35),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF252B3D)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter Your Text',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 155,
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF252B3D)),
                  ),
                  child: TextField(
                    controller: inputController,
                    enabled: !isHumanising,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(color: Colors.white, fontSize: 15),
                    decoration: const InputDecoration(
                      hintText: 'Paste your text here...',
                      hintStyle: TextStyle(
                        color: Color(0xFF687087),
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(18),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: isHumanising ? null : humaniseText,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7658F5),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF40366F),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isHumanising) ...[
                        const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(
                        isHumanising ? 'Humanising...' : 'Humanise Text →',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isHumanising) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'The local model may take a few minutes. Please keep the app open.',
                    style: TextStyle(color: Color(0xFF9299AC), fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 20),
            _messageCard(errorMessage!),
          ],
          const SizedBox(height: 25),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF252B3D)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Humanised Output',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (humanisedText.isNotEmpty)
                      TextButton.icon(
                        onPressed: copyOutput,
                        icon: const Icon(Icons.copy, size: 17),
                        label: const Text('Copy'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF9B7CFF),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 180),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF252B3D)),
                  ),
                  child: humanisedText.isEmpty
                      ? Text(
                          isHumanising
                              ? 'Waiting for the model response...'
                              : 'Your humanised text will appear here...',
                          style: const TextStyle(
                            color: Color(0xFF687087),
                            fontSize: 15,
                          ),
                        )
                      : SelectableText(
                          humanisedText,
                          style: const TextStyle(
                            color: Color(0xFFD9DDEA),
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _messageCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFF5C7A)),
      ),
      child: SelectableText(
        message,
        style: const TextStyle(color: Color(0xFFFF8A9D)),
      ),
    );
  }
}
