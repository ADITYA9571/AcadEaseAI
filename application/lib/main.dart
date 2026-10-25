import 'package:flutter/material.dart';
import 'pages/dashboard_page.dart';
import 'pages/document_parser_page.dart';
import 'pages/humaniser_page.dart';
import 'pages/future_work_page.dart';

void main() {
  runApp(const ResearchGapApp());
}

class ResearchGapApp extends StatelessWidget {
  const ResearchGapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AcadEase AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF080B14),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C5CFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const ResearchShell(),
    );
  }
}

class ResearchShell extends StatefulWidget {
  const ResearchShell({super.key});

  @override
  State<ResearchShell> createState() => _ResearchShellState();
}

class _ResearchShellState extends State<ResearchShell> {
  int selectedIndex = 0;

  final List<String> menuItems = [
  'Dashboard',
  'Smart Paper Reader',
  'AI Text Humanizer',
  'Future Work Generator',
  ];

  final List<IconData> menuIcons = [
  Icons.home_outlined,
  Icons.menu_book_outlined,
  Icons.auto_awesome,
  Icons.trending_up,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // SIDEBAR
          Container(
            width: 250,
            decoration: const BoxDecoration(
              color: Color(0xFF0C101C),
              border: Border(
                right: BorderSide(
                  color: Color(0xFF202536),
                ),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 25),

                // LOGO
                Row(
                  children: [
                    const SizedBox(width: 25),

                    Container(
                      width: 55,
                      height: 55,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF7C5CFF),
                            Color(0xFF4F8CFF),
                          ],
                        ),
                        borderRadius: BorderRadius.all(
                          Radius.circular(16),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'R',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ResearchGap',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'AI Research Assistant',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Color(0xFF8D94A8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 45),

                const Padding(
                  padding: EdgeInsets.only(left: 35),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'WORKSPACE',
                      style: TextStyle(
                        color: Color(0xFF666D80),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // SIDEBAR MENU
                Expanded(
                  child: ListView.builder(
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      final selected = selectedIndex == index;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 3,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFF211B3D)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  menuIcons[index],
                                  size: 21,
                                  color: selected
                                      ? const Color(0xFF9B7CFF)
                                      : const Color(0xFF8990A3),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    menuItems[index],
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFF9BA1B2),
                                      fontSize: 15,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'OUTPUT',
                      style: TextStyle(
                        color: Color(0xFF666D80),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // MAIN CONTENT
          Expanded(
            child: _buildPage(),
          ),
        ],
      ),
    );
  }

  Widget _buildPage() {
  switch (selectedIndex) {
    case 0:
  return DashboardPage(
    onNavigate: (index) {
      setState(() {
        selectedIndex = index;
      });
    },
  );

    case 1:
      return const MyPapersPage();

    case 2:
      return const HumaniserPage();

    case 3:
      return const FutureWorkPage();

    default:
    return DashboardPage(
      onNavigate: (index) {
        setState(() {
          selectedIndex = index;
        });
      },
    );
  }
}
}