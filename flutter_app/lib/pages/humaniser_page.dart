import 'package:flutter/material.dart';

class HumaniserPage extends StatefulWidget {
  const HumaniserPage({super.key});

  @override
  State<HumaniserPage> createState() => _HumaniserPageState();
}

class _HumaniserPageState extends State<HumaniserPage> {
  final TextEditingController inputController = TextEditingController();

  String humanisedText = '';

  void humaniseText() {
    final input = inputController.text.trim();

    if (input.isEmpty) {
      setState(() {
        humanisedText = '';
      });
      return;
    }

    // Temporary output.
    // Later this will be replaced with the Python/FastAPI AI model.
    setState(() {
      humanisedText =
          'Your humanised text will appear here after the AI model processes your input.';
    });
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
          // AI TOOL LABEL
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

          // TITLE
          const Text(
            'AI Humaniser',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // DESCRIPTION
          const Text(
            'Rewrite AI-generated text to make it sound more natural and human.',
            style: TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 35),

          // INPUT CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF252B3D),
              ),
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

                // TEXT INPUT
                Container(
                  height: 155,
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF252B3D),
                    ),
                  ),
                  child: TextField(
                    controller: inputController,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Paste your AI-generated text here...',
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

                // HUMANISE BUTTON
                ElevatedButton(
                  onPressed: humaniseText,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7658F5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Humanise Text →',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // OUTPUT CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF252B3D),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Humanised Output',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),

                // OUTPUT BOX
                Container(
                  width: double.infinity,
                  height: 180,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF252B3D),
                    ),
                  ),
                  child: humanisedText.isEmpty
                      ? const Text(
                          'Your humanised text will appear here...',
                          style: TextStyle(
                            color: Color(0xFF687087),
                            fontSize: 15,
                          ),
                        )
                      : SingleChildScrollView(
                          child: Text(
                            humanisedText,
                            style: const TextStyle(
                              color: Color(0xFFD9DDEA),
                              fontSize: 15,
                              height: 1.6,
                            ),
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
}