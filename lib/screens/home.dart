import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:douc_safe/supabase_services/connection.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:douc_safe/screens/folder_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = false;
  bool _creatingFolder = false;
  User? _currentUser;
  List<String> _userFolders = [];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUserFolders() async {
    if (_currentUser == null) return;

    setState(() => _loading = true);
    try {
      print('[_loadUserFolders] Attempting to load folders for user: ${_currentUser!.id}');
      final storage = SupabaseConnection.client.storage.from('collegerkuse');
      final List<FileObject> filesAndFolders = await storage.list(
        path: '${_currentUser!.id}/',
      );
      print('[_loadUserFolders] Files and folders retrieved: ${filesAndFolders.length}');

      final Set<String> folderNames = {};
      for (final fileObject in filesAndFolders) {
        final String name = fileObject.name;
        final String pathWithoutUserId = name.replaceFirst('${_currentUser!.id}/', '');
        if (pathWithoutUserId.isNotEmpty) {
          final parts = pathWithoutUserId.split('/');
          if (parts.isNotEmpty) {
            folderNames.add(parts.first);
          }
        }
      }

      setState(() {
        _userFolders = folderNames.toList()..sort();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading folders: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _loadUser() {
    final user = SupabaseConnection.client.auth.currentUser;
    if (user != null) {
      setState(() => _currentUser = user);
      print('Current user: ${_currentUser!.email}');
      _loadUserFolders();
    } else {
      // Not signed in, redirect to login
      Future.delayed(Duration.zero, () {
        Navigator.pushReplacementNamed(context, '/login');
      });
    }
  }

  Future<void> _signOut() async {
    try {
      await SupabaseConnection.client.auth.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createUserFolder() async {
    final user = SupabaseConnection.client.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error: Not signed in'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _creatingFolder = true);

    try {
      print('[_createUserFolder] Attempting to create folder for user: ${user.id}');
      final bucket = 'collegerkuse';
      final folderPath = '${user.id}/';
      final storage = SupabaseConnection.client.storage.from(bucket);
      print('[_createUserFolder] Checking if folder exists at path: $folderPath');

      // Check if folder exists
      final existing = await storage.list(path: folderPath);
      if (existing.isNotEmpty) {
        print('[_createUserFolder] Folder already exists for user: ${user.id}');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Folder already exists')),
        );
        return;
      }
      print('[_createUserFolder] Folder does not exist, creating placeholder file.');

      // Create placeholder file
      final placeholderPath = '${folderPath}placeholder.txt';
      final placeholderContent = 'Folder placeholder for user ${user.id}';

      await storage.uploadBinary(
        placeholderPath,
        Uint8List.fromList(placeholderContent.codeUnits),
        fileOptions: const FileOptions(contentType: 'text/plain'),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User folder created successfully'),
          backgroundColor: Colors.green,
        ),
      );
      print('[_createUserFolder] User folder created successfully for user: ${user.id}');
    } on StorageException catch (se) {
      print('[_createUserFolder] Storage error: ${se.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Storage error: ${se.message}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      print('[_createUserFolder] General error: ${e.toString()}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) setState(() => _creatingFolder = false);
      print('[_createUserFolder] Folder creation process finished.');
    }
  }

  // Get icon for folder name
  IconData getIconForFolder(String folderName) {
    switch (folderName) {
      case 'ID Proofs': return Icons.badge;
      case 'Academic': return Icons.school;
      case 'Medical': return Icons.medical_services;
      case 'Finance': return Icons.account_balance_wallet;
      case 'Vehicles': return Icons.directions_car;
      default: return Icons.folder;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DocuSafe'),
            if (_currentUser != null)
              Text(
                _currentUser!.email ?? 'No email',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
        actions: [
          // Create folder button
          if (_creatingFolder)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _userFolders.isEmpty
              ? const Center(child: Text('No folders found'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 40,
                    childAspectRatio: 1,
                  ),
                  itemCount: _userFolders.length,
                  itemBuilder: (context, index) {
                    final folderName = _userFolders[index];
                    return Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                  onTap: () async {
  final bucketName = 'collegerkuse';
  final userId = _currentUser!.id;

  final storage = SupabaseConnection.client.storage.from(bucketName);
  final List<FileObject> files = await storage.list(path: '$userId/$folderName/');

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => FolderDetailScreen(
        folderName: folderName,
        userId: userId,
        bucketName: bucketName,
      ),
    ),
  );
},

                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              getIconForFolder(folderName),
                              size: 50,
                              color: Colors.teal
                            ),
                            const SizedBox(height: 12),
                            Text(
                              folderName,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/addDocumentScreen'),
        backgroundColor: Colors.teal,
        tooltip: 'Add Document',
        child: const Icon(Icons.add),
      ),
    );
  }
}
