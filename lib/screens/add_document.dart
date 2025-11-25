import 'package:flutter/material.dart';

class AddDocumentScreen extends StatelessWidget {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  AddDocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Document'),
        // backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Document Title
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Document Title',
                labelStyle: TextStyle(color: Colors.teal),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Dropdown
            DropdownButtonFormField<String>(
              items: [
                'ID Proofs',
                'Academic',
                'Medical',
                'Finance',
                'Vehicles',
                'Others'
              ]
                  .map((category) =>
                      DropdownMenuItem(value: category, child: Text(category)))
                  .toList(),
              onChanged: (value) {},
              decoration: const InputDecoration(
                labelText: 'Category',
                labelStyle: TextStyle(color: Colors.teal),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
              ),
              ),
            const SizedBox(height: 12),

            // Notes
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                labelStyle: TextStyle(color: Colors.teal),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 20),

            // Upload from Gallery
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.upload_file, color: Colors.teal),
                label: const Text('Upload from Gallery', style: TextStyle(color: Colors.teal)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color.fromRGBO(0, 150, 136, 1)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Scan with Camera
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.camera_alt, color: Colors.teal),
                label: const Text('Scan with Camera', style: TextStyle(color: Colors.teal)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.teal),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Extract Text (OCR)
            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton.icon(
            //     onPressed: () {},
            //     icon: const Icon(Icons.text_snippet, color: Colors.teal),
            //     label: const Text('Extract Text (OCR)', style: TextStyle(color: Colors.teal)),
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.white,
            //       padding: const EdgeInsets.symmetric(vertical: 16),
            //       side: const BorderSide(color: Colors.teal),
            //     ),
            //   ),
            // ),
            // const SizedBox(height: 20),

            // Save Document
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.teal),
                ),
                child: const Text('Save Document', style: TextStyle(color: Colors.teal)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
