import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class MyPapersPage extends StatefulWidget {
  const MyPapersPage({super.key});

  @override
  State<MyPapersPage> createState() => _MyPapersPageState();
}

class _MyPapersPageState extends State<MyPapersPage> {
  PlatformFile? selectedFile;

  // Pick PDF file
  Future<void> pickPDF() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (file != null) {
      setState(() {
        selectedFile = file;
      });
    }
  }

  // Remove selected file
  void removeFile() {
    setState(() {
      selectedFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TOP BAR
          Row(
            children: [
              const Text(
                'Workspace  /  ',
                style: TextStyle(
                  color: Color(0xFF737B91),
                  fontSize: 15,
                ),
              ),
              const Text(
                'My Papers',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
            ],
          ),

          const SizedBox(height: 45),

          // PAGE TITLE
          const Text(
            'My Papers',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Upload and manage your research papers.',
            style: TextStyle(
              color: Color(0xFF9299AC),
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 35),

          // UPLOAD AREA
          if (selectedFile == null)
            _buildUploadArea()
          else
            _buildPaperCard(),
        ],
      ),
    );
  }

  // Upload area
  Widget _buildUploadArea() {
    return GestureDetector(
      onTap: pickPDF,
      child: Container(
        width: double.infinity,
        height: 280,
        decoration: BoxDecoration(
          color: const Color(0xFF111625),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF343B52),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: const Color(0xFF211B3D),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                size: 40,
                color: Color(0xFF9B7CFF),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Upload a research paper',
              style: TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Select a PDF file from your computer',
              style: TextStyle(
                color: Color(0xFF9299AC),
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: pickPDF,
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
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Selected paper card
  Widget _buildPaperCard() {
    final file = selectedFile!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF252B3D),
        ),
      ),
      child: Row(
        children: [
          // PDF ICON
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: const Color(0xFF291D3D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              color: Color(0xFFFF5C7A),
              size: 34,
            ),
          ),

          const SizedBox(width: 20),

          // FILE INFORMATION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${((file.lengthSync() ?? 0) / 1024 / 1024).toStringAsFixed(2)} MB',
                  style: const TextStyle(
                    color: Color(0xFF9299AC),
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Ready for analysis',
                  style: TextStyle(
                    color: Color(0xFF2DE58B),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          // REMOVE BUTTON
          IconButton(
            onPressed: removeFile,
            tooltip: 'Remove paper',
            icon: const Icon(
              Icons.delete_outline,
              color: Color(0xFFFF5C7A),
            ),
          ),
        ],
      ),
    );
  }
}