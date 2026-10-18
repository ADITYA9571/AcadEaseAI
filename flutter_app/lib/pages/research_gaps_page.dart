import 'package:flutter/material.dart';

class ResearchGapsPage extends StatelessWidget {
  const ResearchGapsPage({super.key});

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
            'MODULE 03 · CORE',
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
            'Research Gap Detection',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Identify unexplored areas from the research landscape.',
            style: TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 38),

          // ============================================================
          // MAIN RESEARCH GAP CARD
          // ============================================================

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 40,
              vertical: 40,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0x664F3D9C),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF211D3D),
                  Color(0xFF151426),
                ],
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // --------------------------------------------------------
                // CONFIDENCE CIRCLE
                // --------------------------------------------------------

                SizedBox(
                  width: 150,
                  height: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 140,
                        height: 140,
                        child: CircularProgressIndicator(
                          value: 0.92,
                          strokeWidth: 8,
                          backgroundColor: const Color(0xFF302851),
                          valueColor:
                              const AlwaysStoppedAnimation<Color>(
                            Color(0xFF9B5CFF),
                          ),
                        ),
                      ),

                      const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '92%',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Confidence',
                            style: TextStyle(
                              color: Color(0xFF9299AC),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 55),

                // --------------------------------------------------------
                // GAP INFORMATION
                // --------------------------------------------------------

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RESEARCH GAP DETECTED',
                        style: TextStyle(
                          color: Color(0xFFF05B9D),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Text(
                        'Vision Transformers on real-field crop images '
                        'under low-light conditions',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Very few studies have applied Vision Transformers '
                        'to real-field crop images captured under low-light '
                        'conditions.',
                        style: TextStyle(
                          color: Color(0xFF9299AC),
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // TAGS
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _buildTag('Computer Vision'),
                          _buildTag('Vision Transformer'),
                          _buildTag('Real-World Dataset'),
                          _buildTag('Low-Light'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ============================================================
          // THREE INFORMATION CARDS
          // ============================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildInfoCard(
                  label: 'COMMON APPROACH',
                  title: 'CNN + Laboratory Images',
                  description:
                      'Most reviewed papers use conventional CNN '
                      'architectures.',
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildInfoCard(
                  label: 'UNDEREXPLORED',
                  title: 'Real-Field Conditions',
                  description:
                      'Real-world environmental conditions receive '
                      'limited attention.',
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildInfoCard(
                  label: 'OPPORTUNITY',
                  title: 'Transformer-Based Models',
                  description:
                      'There is an opportunity to investigate '
                      'transformer architectures.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TAG
  // ============================================================

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF151A2A),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: const Color(0xFF252B3D),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF9299AC),
          fontSize: 11,
        ),
      ),
    );
  }

  // ============================================================
  // INFORMATION CARD
  // ============================================================

  Widget _buildInfoCard({
    required String label,
    required String title,
    required String description,
  }) {
    return Container(
      height: 148,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: const Color(0xFF101522),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF252B3D),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF70809A),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            description,
            style: const TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}