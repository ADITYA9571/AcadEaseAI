import 'package:flutter/material.dart';

class DashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigate;

  const DashboardPage({super.key, required this.onNavigate});

  static const Color background = Color(0xFF080B14);
  static const Color surface = Color(0xFF101522);
  static const Color border = Color(0xFF252B3D);
  static const Color purple = Color(0xFFA78BFA);
  static const Color blue = Color(0xFF60A5FA);

  @override
  Widget build(BuildContext context) {
    final modules = [
      _Module(
        number: '01',
        title: 'Smart Paper Reader',
        description:
            'Extract important insights, methods, datasets, '
            'limitations and findings from research papers.',
        icon: Icons.menu_book_rounded,
        color: purple,
        iconBackground: const Color(0xFF292044),
        onTap: () => onNavigate(1),
      ),

      _Module(
        number: '02',
        title: 'AI Text Humanizer',
        description:
            'Refine your text into natural, readable writing '
            'while preserving its original meaning.',
        icon: Icons.auto_awesome_rounded,
        color: blue,
        iconBackground: const Color(0xFF172D45),
        onTap: () => onNavigate(2),
      ),

      _Module(
        number: '03',
        title: 'Future Work Generator',
        description:
            'Explore potential research directions using '
            'identified limitations and future opportunities.',
        icon: Icons.trending_up_rounded,
        color: const Color(0xFF4ADE80),
        iconBackground: const Color(0xFF183629),
        onTap: () => onNavigate(3),
      ),
    ];

    return Scaffold(
      backgroundColor: background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth < 600 ? 20.0 : 40.0;

          final columns = constraints.maxWidth >= 1050
              ? 3
              : constraints.maxWidth >= 650
              ? 2
              : 1;

          const gap = 18.0;
          final cardWidth =
              (constraints.maxWidth -
                  horizontalPadding * 2 -
                  gap * (columns - 1)) /
              columns;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              32,
              horizontalPadding,
              40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text(
                      'Workspace',
                      style: TextStyle(color: Color(0xFF9299AC), fontSize: 14),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        Icons.chevron_right,
                        color: Color(0xFF646D7D),
                        size: 18,
                      ),
                    ),
                    Text(
                      'Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 36),

                // Welcome section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: border),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF19152D),
                        Color(0xFF101522),
                        Color(0xFF0D111D),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF292044),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'AI-POWERED RESEARCH WORKSPACE',
                          style: TextStyle(
                            color: purple,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),

                      const SizedBox(height: 4),

                      const Text(
                        'Your research made smarter with AI.',
                        style: TextStyle(
                          color: purple,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.8,
                        ),
                      ),

                      const SizedBox(height: 16),

                      const Text(
                        'Read research papers, refine your writing, '
                        'and discover new directions for your work '
                        'in one place.',
                        style: TextStyle(
                          color: Color(0xFF9299AC),
                          fontSize: 14,
                          height: 1.8,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 42),

                // Module heading
                const Text(
                  'YOUR WORKSPACE',
                  style: TextStyle(
                    color: purple,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Available modules',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Select a tool to get started.',
                  style: TextStyle(color: Color(0xFF9299AC), fontSize: 14),
                ),

                const SizedBox(height: 24),

                // Only the three requested modules
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: modules.map((module) {
                    return SizedBox(
                      width: cardWidth,
                      child: _ModuleCard(module: module),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Module {
  final String number;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final VoidCallback onTap;

  const _Module({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.iconBackground,
    required this.onTap,
  });
}

class _ModuleCard extends StatefulWidget {
  final _Module module;

  const _ModuleCard({required this.module});

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final module = widget.module;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.translationValues(0, isHovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: isHovered ? const Color(0xFF171D2E) : const Color(0xFF101522),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isHovered ? module.color : const Color(0xFF252B3D),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: module.onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: module.iconBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(module.icon, color: module.color, size: 25),
                      ),
                      const Spacer(),
                      Text(
                        module.number,
                        style: const TextStyle(
                          color: Color(0xFF646D7D),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    module.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    module.description,
                    style: const TextStyle(
                      color: Color(0xFF9299AC),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Text(
                        'Open module',
                        style: TextStyle(
                          color: module.color,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: module.color,
                        size: 17,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
