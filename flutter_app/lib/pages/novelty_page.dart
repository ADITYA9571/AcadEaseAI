import 'package:flutter/material.dart';

class NoveltyPage extends StatefulWidget {
  const NoveltyPage({super.key});

  @override
  State<NoveltyPage> createState() => _NoveltyPageState();
}

class _NoveltyPageState extends State<NoveltyPage> {
  final TextEditingController ideaController = TextEditingController();

  bool analyzed = false;

  void analyzeNovelty() {
    if (ideaController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      analyzed = true;
    });
  }

  @override
  void dispose() {
    ideaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(55, 55, 55, 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============================================================
          // MODULE LABEL
          // ============================================================

          const Text(
            'MODULE 04',
            style: TextStyle(
              color: Color(0xFF9B7CFF),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 12),

          // ============================================================
          // TITLE
          // ============================================================

          const Text(
            'Novelty Analyzer',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Evaluate how unique your research idea is compared with existing work.',
            style: TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 38),

          // ============================================================
          // RESEARCH IDEA CARD
          // ============================================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF252B3D),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Research Idea',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),

                // TEXT INPUT
                Container(
                  height: 170,
                  decoration: BoxDecoration(
                    color: const Color(0xFF090D16),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFF252B3D),
                    ),
                  ),
                  child: TextField(
                    controller: ideaController,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                    ),
                    decoration: const InputDecoration(
                      hintText:
                          'Example: Vision Transformer for rice disease detection using drone images.',
                      hintStyle: TextStyle(
                        color: Color(0xFF687087),
                        fontSize: 15,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(18),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // ANALYZE BUTTON
                ElevatedButton(
                  onPressed: analyzeNovelty,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7658F5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Analyze Novelty →',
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

          // ============================================================
          // NOVELTY SCORE CARD
          // ============================================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(40, 35, 40, 35),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF252B3D),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NOVELTY SCORE',
                  style: TextStyle(
                    color: Color(0xFF9B7CFF),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 22),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SCORE
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '86%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 62,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),

                          const SizedBox(height: 15),

                          const Text(
                            'HIGH INNOVATION',
                            style: TextStyle(
                              color: Color(0xFF2DE58B),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // SIMILAR PAPERS
                    Expanded(
                      child: _buildMetric(
                        value: '4',
                        label: 'Similar Papers',
                      ),
                    ),

                    // NOVELTY
                    Expanded(
                      child: _buildMetric(
                        value: '86%',
                        label: 'Novelty',
                      ),
                    ),

                    // INNOVATION LEVEL
                    Expanded(
                      child: _buildMetric(
                        value: 'High',
                        label: 'Innovation Level',
                      ),
                    ),
                  ],
                ),

                if (analyzed) ...[
                  const SizedBox(height: 30),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1320),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF252B3D),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Color(0xFF2DE58B),
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Your research idea has been submitted for novelty analysis.',
                            style: TextStyle(
                              color: Color(0xFF9299AC),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // METRIC
  // ============================================================

  Widget _buildMetric({
    required String value,
    required String label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF9299AC),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}