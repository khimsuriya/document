import 'package:flutter/material.dart';

class DocumentCategoryPage extends StatefulWidget {
  final String categoryName;

  const DocumentCategoryPage({super.key, required this.categoryName});

  @override
  _DocumentCategoryPageState createState() => _DocumentCategoryPageState();
}

class _DocumentCategoryPageState extends State<DocumentCategoryPage> {
  // Predefined dummy data for demonstration
  List<String> documents = [];

  @override
  void initState() {
    super.initState();

    // Add some dummy documents for demonstration
    documents = [
      'Aadhaar Card.pdf',
      'PAN Card.pdf',
      'Passport.pdf',
      'Voter ID.pdf',
      'Driver License.pdf',
      'Employee ID.pdf',
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        // backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.pushNamed(context, '/search', arguments: {
                'categoryName': widget.categoryName,
                'documents': documents,
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: documents.isEmpty
            ? const Center(
                child: Text(
                  "No documents added yet",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: documents.length,
                itemBuilder: (context, index) {
                  final doc = documents[index];
                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.insert_drive_file, color: Colors.teal),
                      title: Text(doc),
                      onTap: () {
                        // Navigate to document detail page (optional)
                        Navigator.pushNamed(context, '/documentDetail', arguments: doc);
                      },
                    ),
                  );
                },
              ),
      ),
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: Colors.teal,
      //   child: const Icon(Icons.add),
      //   onPressed: () async {
      //     final result = await Navigator.pushNamed(
      //       context,
      //       '/addDocument',
      //       arguments: widget.categoryName,
      //     );

      //     if (result != null && result is String) {
      //       setState(() {
      //         documents.add(result);
      //       });
      //     }
      //   },
      // ),
    );
  }
}
