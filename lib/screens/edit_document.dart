import 'package:flutter/material.dart';

class EditDocumentScreen extends StatefulWidget {
  final String title;
  final String notes;

  const EditDocumentScreen({
    super.key,
    required this.title,
    required this.notes,
  });

  @override
  _EditDocumentScreenState createState() => _EditDocumentScreenState();
}

class _EditDocumentScreenState extends State<EditDocumentScreen> {
  late TextEditingController titleController;
  late TextEditingController categoryController;
  late TextEditingController notesController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.title);
    categoryController = TextEditingController(text: "ID Proof"); // fixed value
    notesController = TextEditingController(text: widget.notes);
  }

  @override
  void dispose() {
    titleController.dispose();
    categoryController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void _saveDocument() {
    Navigator.pop(context, {
      'title': titleController.text,
      'category': categoryController.text,
      'notes': notesController.text,
    });
  }

  @override
  Widget build(BuildContext context) {
    // Common teal-styled text field decoration
    InputDecoration tealInputDecoration(String label) {
      return InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.teal),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.teal, width: 2),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.teal, width: 1.5),
        ),
        disabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.teal, width: 1.5),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Edit Document",
          style: TextStyle(color: Colors.black),
        ),
        // backgroundColor: Colors.white,
        // elevation: 1,
        // iconTheme: const IconThemeData(color: Colors.teal),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              cursorColor: Colors.teal,
              decoration: tealInputDecoration("Title"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: categoryController,
              enabled: false, // disable editing
              cursorColor: Colors.teal,
              decoration: tealInputDecoration("Category"),
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: notesController,
              cursorColor: Colors.teal,
              maxLines: 3,
              decoration: tealInputDecoration("Notes"),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              ),
              onPressed: _saveDocument,
              child: const Text(
                "Update",
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          ],
        ),
      ),
    );
  }
}
