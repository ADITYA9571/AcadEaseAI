import 'package:flutter/material.dart';

class FutureWorkPage extends StatelessWidget {
  const FutureWorkPage({super.key});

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
            'MODULE 05',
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
            'Future Work Generator',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Generate research directions based on detected gaps and limitations.',
            style: TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 40),

          // ============================================================
          // FIRST ROW
          // ============================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildFutureWorkCard(
                  number: '01',
                  title: 'Use real-world datasets',
                  description:
                      'Replace laboratory datasets with diverse, real-world field data.',
                ),
              ),

              const SizedBox(width: 20),

              Expanded(
                child: _buildFutureWorkCard(
                  number: '02',
                  title: 'Combine weather data with image analysis',
                  description:
                      'Integrate environmental information to improve contextual disease prediction.',
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ============================================================
          // SECOND ROW
          // ============================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildFutureWorkCard(
                  number: '03',
                  title: 'Develop lightweight models',
                  description:
                      'Optimize models for deployment on mobile and edge devices.',
                ),
              ),

              const SizedBox(width: 20),

              Expanded(
                child: _buildFutureWorkCard(
                  number: '04',
                  title: 'Integrate Explainable AI',
                  description:
                      'Improve transparency and help researchers understand model predictions.',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FUTURE WORK CARD
  // ============================================================

  Widget _buildFutureWorkCard({
    required String number,
    required String title,
    required String description,
  }) {
    return Container(
      height: 150,
      padding: const EdgeInsets.symmetric(
        horizontal: 32,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF101522),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF252B3D),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // NUMBER
          SizedBox(
            width: 42,
            child: Text(
              number,
              style: const TextStyle(
                color: Color(0xFFA78BFA),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(width: 5),

          // CONTENT
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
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
          ),
        ],
      ),
    );
  }
}