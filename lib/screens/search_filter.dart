import 'package:flutter/material.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  _SearchFilterScreenState createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<String> allDocuments = [];
  List<String> filteredDocuments = [];
  String categoryName = "";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments;
    if (args != null && args is Map) {
      categoryName = args['categoryName'];
      allDocuments = List<String>.from(args['documents']);
      filteredDocuments = List.from(allDocuments);
    }
  }

  void _filterDocuments(String query) {
    final results = allDocuments
        .where((doc) => doc.toLowerCase().contains(query.toLowerCase()))
        .toList();

    setState(() {
      filteredDocuments = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Search in $categoryName")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search documents...',
                prefixIcon: Icon(Icons.search),
                // border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: _filterDocuments,
            ),
            SizedBox(height: 20),
            Expanded(
              child: filteredDocuments.isEmpty
                  ? Center(
                      child: Text(
                        "No documents found",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredDocuments.length,
                      itemBuilder: (context, index) {
                        final doc = filteredDocuments[index];
                        return Card(
                          elevation: 2,
                          margin: EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: Icon(Icons.insert_drive_file, color: Colors.teal),
                            title: Text(doc),
                            onTap: () {
                              Navigator.pushNamed(context, '/documentDetail');
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
