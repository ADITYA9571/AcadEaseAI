import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(55, 45, 55, 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============================================================
          // TOP BAR
          // ============================================================

          Row(
            children: [
              const Text(
                'Workspace / ',
                style: TextStyle(
                  color: Color(0xFF697284),
                  fontSize: 13,
                ),
              ),
              const Text(
                'Research Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              // Search button
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF0D111D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF252B3D),
                  ),
                ),
                child: const Icon(
                  Icons.search,
                  color: Color(0xFF9AA2B1),
                  size: 21,
                ),
              ),

              const SizedBox(width: 14),

              // New Analysis button
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF8B5CF6),
                      Color(0xFF4F8CFF),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F8CFF).withOpacity(0.15),
                      blurRadius: 25,
                    ),
                  ],
                ),
                child: const Text(
                  '+ New Analysis',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 45),

          // ============================================================
          // HERO SECTION
          // ============================================================

          Container(
            width: double.infinity,
            height: 500,
            padding: const EdgeInsets.symmetric(
              horizontal: 65,
              vertical: 55,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF252B3D),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF111625),
                  Color(0xFF0D111D),
                ],
              ),
            ),
            child: Row(
              children: [
                // --------------------------------------------------------
                // LEFT SIDE
                // --------------------------------------------------------

                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'AI-POWERED RESEARCH DISCOVERY',
                        style: TextStyle(
                          color: Color(0xFF9B7CFF),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.6,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Find the gap.',
                        style: TextStyle(
                          color: Color(0xFFF4F6FB),
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          height: 1.1,
                          letterSpacing: -1.5,
                        ),
                      ),

                      ShaderMask(
                        shaderCallback: (bounds) {
                          return const LinearGradient(
                            colors: [
                              Color(0xFFA78BFA),
                              Color(0xFF60A5FA),
                            ],
                          ).createShader(bounds);
                        },
                        child: const Text(
                          'Build something new.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            height: 1.1,
                            letterSpacing: -1.5,
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const SizedBox(
                        width: 570,
                        child: Text(
                          'Upload research papers, compare existing work, '
                          'discover research gaps, and validate your ideas '
                          'with AI.',
                          style: TextStyle(
                            color: Color(0xFF9299AC),
                            fontSize: 15,
                            height: 1.7,
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Start Analysis button
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF8B5CF6),
                              Color(0xFF4F8CFF),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4F8CFF)
                                  .withOpacity(0.15),
                              blurRadius: 25,
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Start Research Analysis',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              '→',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // --------------------------------------------------------
                // RIGHT SIDE AI VISUAL
                // --------------------------------------------------------

                Expanded(
                  flex: 4,
                  child: SizedBox(
                    height: 330,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer orbit
                        Container(
                          width: 330,
                          height: 175,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0x338B5CF6),
                            ),
                            borderRadius:
                                BorderRadius.circular(180),
                          ),
                          transform: Matrix4.rotationZ(-0.18),
                        ),

                        // Inner orbit
                        Container(
                          width: 230,
                          height: 230,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0x338B5CF6),
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),

                        // Glow
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF8B5CF6)
                                    .withOpacity(0.35),
                                blurRadius: 60,
                                spreadRadius: 15,
                              ),
                            ],
                          ),
                        ),

                        // AI Core
                        Container(
                          width: 105,
                          height: 105,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Color(0xFF8066FF),
                                Color(0xFF3D35A0),
                                Color(0xFF171B3D),
                              ],
                            ),
                          ),
                          child: const Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Text(
                                '✦',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 30,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'AI',
                                style: TextStyle(
                                  color: Color(0xFFDCD7FF),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // PDF node
                        Positioned(
                          top: 20,
                          right: 20,
                          child: _buildFloatingNode(
                            'PDF',
                            const Color(0xFF60A5FA),
                          ),
                        ),

                        // GAP node
                        Positioned(
                          bottom: 30,
                          left: 20,
                          child: _buildFloatingNode(
                            'GAP',
                            const Color(0xFFF472B6),
                          ),
                        ),

                        // 86% node
                        Positioned(
                          bottom: 90,
                          right: 0,
                          child: _buildFloatingNode(
                            '86%',
                            const Color(0xFF4ADE80),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          // ============================================================
          // STATISTICS
          // ============================================================

          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Papers Analyzed',
                  value: '12',
                  description: 'Research papers processed',
                  icon: Icons.article_outlined,
                  iconColor: const Color(0xFFA78BFA),
                  iconBackground: const Color(0x1F8B5CF6),
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildStatCard(
                  title: 'Research Gaps',
                  value: '5',
                  description: 'Potential opportunities found',
                  icon: Icons.diamond_outlined,
                  iconColor: const Color(0xFF60A5FA),
                  iconBackground: const Color(0x1F4F8CFF),
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildStatCard(
                  title: 'Ideas Analyzed',
                  value: '4',
                  description: 'Novelty evaluations',
                  icon: Icons.auto_awesome,
                  iconColor: const Color(0xFFF472B6),
                  iconBackground: const Color(0x1FEC4899),
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildStatCard(
                  title: 'Reports',
                  value: '2',
                  description: 'Research reports generated',
                  icon: Icons.assessment_outlined,
                  iconColor: const Color(0xFF4ADE80),
                  iconBackground: const Color(0x1F22C55E),
                ),
              ),
            ],
          ),

          const SizedBox(height: 55),

          // ============================================================
          // RESEARCH WORKFLOW
          // ============================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RESEARCH WORKFLOW',
                      style: TextStyle(
                        color: Color(0xFF9B7CFF),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'AI Research Modules',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const Text(
                '5 Modules',
                style: TextStyle(
                  color: Color(0xFF9299AC),
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ============================================================
          // MODULE CARDS
          // ============================================================

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildModuleCard(
                  number: '01',
                  icon: Icons.article_outlined,
                  iconColor: const Color(0xFFA78BFA),
                  iconBackground: const Color(0x1F8B5CF6),
                  title: 'Smart Paper Reader',
                  description:
                      'Extract titles, authors, algorithms, datasets, '
                      'accuracy, limitations and future work.',
                  buttonText: 'Open Module →',
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildModuleCard(
                  number: '02',
                  icon: Icons.compare_arrows,
                  iconColor: const Color(0xFF60A5FA),
                  iconBackground: const Color(0x1F4F8CFF),
                  title: 'Paper Comparison',
                  description:
                      'Compare algorithms, datasets, performance, '
                      'similarities and differences.',
                  buttonText: 'Open Module →',
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildModuleCard(
                  number: '03',
                  icon: Icons.diamond_outlined,
                  iconColor: const Color(0xFFF472B6),
                  iconBackground: const Color(0x1FEC4899),
                  title: 'Research Gap Detection',
                  description:
                      'Discover areas where existing research is limited '
                      'and identify unexplored opportunities.',
                  buttonText: 'Detect Research Gaps →',
                  featured: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildModuleCard(
                  number: '04',
                  icon: Icons.auto_awesome,
                  iconColor: const Color(0xFFFBBF24),
                  iconBackground: const Color(0x1FF59E0B),
                  title: 'Novelty Analyzer',
                  description:
                      'Compare your research idea with existing papers '
                      'and calculate its novelty.',
                  buttonText: 'Analyze Novelty →',
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: _buildModuleCard(
                  number: '05',
                  icon: Icons.north_east,
                  iconColor: const Color(0xFF4ADE80),
                  iconBackground: const Color(0x1F22C55E),
                  title: 'Future Work Generator',
                  description:
                      'Generate meaningful research directions from '
                      'detected gaps and limitations.',
                  buttonText: 'Generate Ideas →',
                ),
              ),

              const SizedBox(width: 18),

              // Empty space to match original 3-column grid
              const Expanded(
                child: SizedBox(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FLOATING NODE
  // ============================================================

  Widget _buildFloatingNode(
    String text,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 13,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF171D2E),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: const Color(0xFF252B3D),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // STAT CARD
  // ============================================================

  Widget _buildStatCard({
    required String title,
    required String value,
    required String description,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
  }) {
    return Container(
      height: 175,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF101522),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFF252B3D),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF9299AC),
                    fontSize: 13,
                  ),
                ),
              ),

              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 19,
                ),
              ),
            ],
          ),

          const Spacer(),

          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            description,
            style: const TextStyle(
              color: Color(0xFF646D7D),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MODULE CARD
  // ============================================================

  Widget _buildModuleCard({
    required String number,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required String title,
    required String description,
    required String buttonText,
    bool featured = false,
  }) {
    return Container(
      height: 315,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF101522),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: featured
              ? const Color(0x668B5CF6)
              : const Color(0xFF252B3D),
        ),
      ),
      child: Stack(
        children: [
          if (featured)
            Positioned(
              top: 0,
              right: 0,
              child: Text(
                'CORE MODULE',
                style: const TextStyle(
                  color: Color(0xFFF472B6),
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                number,
                style: const TextStyle(
                  color: Color(0xFF424B5E),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 22,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                description,
                style: const TextStyle(
                  color: Color(0xFF9299AC),
                  fontSize: 12,
                  height: 1.7,
                ),
              ),

              const Spacer(),

              Text(
                buttonText,
                style: const TextStyle(
                  color: Color(0xFFA78BFA),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}