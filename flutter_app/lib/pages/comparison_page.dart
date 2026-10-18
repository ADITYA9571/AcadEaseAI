import 'package:flutter/material.dart';

class ComparisonPage extends StatefulWidget {
  const ComparisonPage({super.key});

  @override
  State<ComparisonPage> createState() => _ComparisonPageState();
}

class _ComparisonPageState extends State<ComparisonPage> {
  String selectedSort = 'Accuracy';

  final List<Map<String, String>> papers = [
    {
      'paper': 'Paper 1',
      'algorithm': 'CNN',
      'dataset': 'PlantVillage',
      'accuracy': '95%',
    },
    {
      'paper': 'Paper 2',
      'algorithm': 'EfficientNet',
      'dataset': 'PlantVillage',
      'accuracy': '98%',
    },
    {
      'paper': 'Paper 3',
      'algorithm': 'Vision Transformer',
      'dataset': 'Real Farm Images',
      'accuracy': '97%',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(55, 55, 55, 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // MODULE LABEL
          const Text(
            'MODULE 02',
            style: TextStyle(
              color: Color(0xFF9B7CFF),
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 12),

          // PAGE TITLE
          const Text(
            'Paper Comparison',
            style: TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          // DESCRIPTION
          const Text(
            'Compare extracted information from your research papers.',
            style: TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 38),

          // COMPARISON CARD
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(32, 30, 32, 25),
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
                // CARD HEADER
                Row(
                  children: [
                    const Text(
                      'Performance Comparison',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    // SORT DROPDOWN
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171D2A),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF252B3D),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedSort,
                          dropdownColor: const Color(0xFF171D2A),
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.white,
                            size: 20,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Accuracy',
                              child: Text('Accuracy'),
                            ),
                            DropdownMenuItem(
                              value: 'Algorithm',
                              child: Text('Algorithm'),
                            ),
                            DropdownMenuItem(
                              value: 'Dataset',
                              child: Text('Dataset'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                selectedSort = value;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // TABLE
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: 1000,
                    child: Column(
                      children: [
                        // TABLE HEADER
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 20,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: Color(0xFF252B3D),
                              ),
                            ),
                          ),
                          child: const Row(
                            children: [
                              SizedBox(
                                width: 190,
                                child: Text(
                                  'PAPER',
                                  style: TextStyle(
                                    color: Color(0xFF687087),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 230,
                                child: Text(
                                  'ALGORITHM',
                                  style: TextStyle(
                                    color: Color(0xFF687087),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 240,
                                child: Text(
                                  'DATASET',
                                  style: TextStyle(
                                    color: Color(0xFF687087),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 180,
                                child: Text(
                                  'ACCURACY',
                                  style: TextStyle(
                                    color: Color(0xFF687087),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 120,
                                child: Text(
                                  'STATUS',
                                  style: TextStyle(
                                    color: Color(0xFF687087),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // TABLE ROWS
                        ...papers.map(
                          (paper) => _buildTableRow(paper),
                        ),
                      ],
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

  Widget _buildTableRow(Map<String, String> paper) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 18,
        horizontal: 20,
      ),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF252B3D),
          ),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 190,
            child: Text(
              paper['paper']!,
              style: const TextStyle(
                color: Color(0xFFE6E8EF),
                fontSize: 14,
              ),
            ),
          ),

          SizedBox(
            width: 230,
            child: Text(
              paper['algorithm']!,
              style: const TextStyle(
                color: Color(0xFFE6E8EF),
                fontSize: 14,
              ),
            ),
          ),

          SizedBox(
            width: 240,
            child: Text(
              paper['dataset']!,
              style: const TextStyle(
                color: Color(0xFFE6E8EF),
                fontSize: 14,
              ),
            ),
          ),

          SizedBox(
            width: 180,
            child: Text(
              paper['accuracy']!,
              style: const TextStyle(
                color: Color(0xFFE6E8EF),
                fontSize: 14,
              ),
            ),
          ),

          SizedBox(
            width: 120,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0x1A22C55E),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'Analyzed',
                  style: TextStyle(
                    color: Color(0xFF4ADE80),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}