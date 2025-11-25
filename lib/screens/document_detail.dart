import 'package:flutter/material.dart';
import 'package:douc_safe/screens/edit_document.dart';

class DocumentDetailScreen extends StatelessWidget {
  final String title;
  final String category;
  final String notes;

  const DocumentDetailScreen({
    super.key,
    required this.title,
    required this.category,
    required this.notes,
  });

  // --- Delete Confirmation ---
  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Delete Document"),
        content: Text("Are you sure you want to delete this document?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Cancel
            child: Text("Cancel",style: TextStyle(color: Colors.teal),),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, 'deleted'); // Pop detail screen with result
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            child: Text("Delete",style: TextStyle(color: Colors.white),),
          ),
        ],
      ),
    );
  }

  // --- Navigate to Edit Screen ---
  void _editDocument(BuildContext context) async {
    final updatedData = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditDocumentScreen(
          title: title,
          // category: category,
          notes: notes,
        ),
      ),
    );

    if (updatedData != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Document updated successfully")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Document Detail'),
        actions: [
          IconButton(
            onPressed: () => _editDocument(context),
            icon: Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () => _confirmDelete(context),
            icon: Icon(Icons.delete),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Title: $title", style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text("Category: $category"),
            SizedBox(height: 8),
            Text("Notes: $notes"),
            SizedBox(height: 16),
            Text("Preview:", style: TextStyle(fontWeight: FontWeight.bold)),
            Container(
              height: 200,
              color: Colors.grey[200],
              child: Center(child: Text("Document Preview Placeholder")),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.download,color: Colors.teal),
              label: Text("Export as PDF",style: TextStyle(color: Colors.teal)),
            ),
            SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.share,color: Colors.teal),
              label: Text("Share Document",style: TextStyle(color: Colors.teal)),
            )
          ],
        ),
      ),
    );
  }
}
