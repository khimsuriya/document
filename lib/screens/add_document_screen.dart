import 'package:flutter/material.dart';
import 'package:douc_safe/supabase_services/connection.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;

class AddDocumentScreen extends StatefulWidget {
  const AddDocumentScreen({super.key});

  @override
  _AddDocumentScreenState createState() => _AddDocumentScreenState();
}

class _AddDocumentScreenState extends State<AddDocumentScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _documentNameController = TextEditingController();
  User? _currentUser;
  List<String> _userFolders = [];
  String? _selectedCategory;
  List<PlatformFile> _selectedFiles = [];
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  bool _uploadAsPdf = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
    _loadSettings();
  }

  @override
  void dispose() {
    _documentNameController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _uploadAsPdf = prefs.getBool('upload_as_pdf') ?? false;
    });
  }

  void _loadUser() {
    final user = SupabaseConnection.client.auth.currentUser;
    if (user != null) {
      setState(() => _currentUser = user);
      _loadUserFolders();
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  Future<void> _loadUserFolders() async {
    if (_currentUser == null) return;

    try {
      final storage = SupabaseConnection.client.storage.from('collegerkuse');
      final filesAndFolders = await storage.list(path: '${_currentUser!.id}/');

      final Set<String> folderNames = {};
      for (final fileObject in filesAndFolders) {
        final name = fileObject.name;
        final pathWithoutUserId = name.replaceFirst('${_currentUser!.id}/', '');
        if (pathWithoutUserId.isNotEmpty) {
          final parts = pathWithoutUserId.split('/');
          if (parts.isNotEmpty) folderNames.add(parts.first);
        }
      }

      setState(() {
        _userFolders = folderNames.toList()..sort();
        if (_userFolders.isNotEmpty) {
          _selectedCategory = _userFolders.first;
        } else {
          _userFolders = ['No Categories Available'];
          _selectedCategory = 'No Categories Available';
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading folders: $e')));
    }
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'docx', 'txt'],
      allowMultiple: true,
    );
    if (result != null) {
      setState(() => _selectedFiles = result.files);
    }
  }

  Future<void> _uploadDocument() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFiles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select files to upload')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
    });

    try {
      final user = _currentUser;
      if (user == null) throw Exception('User not logged in');

      final bucket = 'collegerkuse';
      final storage = SupabaseConnection.client.storage.from(bucket);
      final category = _selectedCategory!;
      if (category == 'No Categories Available') {
        throw Exception('Please create or select a valid category');
      }

      for (int i = 0; i < _selectedFiles.length; i++) {
        final file = _selectedFiles[i];
        final baseFileName = _documentNameController.text.trim().isNotEmpty
            ? _documentNameController.text.trim()
            : path.basenameWithoutExtension(file.name);

        if (file.path == null) throw Exception('File path is null');

        final originalBytes = await File(file.path!).readAsBytes();
        Uint8List fileBytes;
        String fileName;
        String contentType;

        if (_uploadAsPdf) {
          // 🔸 Convert everything to PDF
          final pdf = pw.Document();
          if (file.extension == 'jpg' ||
              file.extension == 'jpeg' ||
              file.extension == 'png') {
            final image = img.decodeImage(originalBytes);
            if (image == null) throw Exception('Error decoding image');
            pdf.addPage(
              pw.Page(
                build: (pw.Context context) =>
                    pw.Center(child: pw.Image(pw.MemoryImage(originalBytes))),
              ),
            );
          } else {
            pdf.addPage(
              pw.Page(
                build: (pw.Context context) =>
                    pw.Center(child: pw.Text('File: ${file.name}')),
              ),
            );
          }
          fileBytes = await pdf.save();
          fileName = '$baseFileName.pdf';
          contentType = 'application/pdf';
        } else {
          // 🔹 Upload exactly as selected
          fileBytes = originalBytes;
          fileName = file.name;
          contentType = file.extension == null
              ? 'application/octet-stream'
              : 'application/${file.extension}';
        }

        final filePath = '${user.id}/$category/$fileName';
        await storage.uploadBinary(
          filePath,
          fileBytes,
          fileOptions: FileOptions(contentType: contentType),
        );

        setState(() => _uploadProgress = (i + 1) / _selectedFiles.length);
      }

      await SupabaseConnection.client.from('documents').insert({
        'user_id': user.id,
        'document_name':
            _documentNameController.text.trim().isNotEmpty
                ? _documentNameController.text.trim()
                : path.basenameWithoutExtension(_selectedFiles.first.name),
        'category': category,
        'file_paths': _selectedFiles
            .map((f) => '${user.id}/$category/${f.name}')
            .toList(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Uploaded ${_selectedFiles.length} file(s) successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error uploading: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _selectedFiles = [];
          _uploadProgress = 0.0;
          _documentNameController.clear();
          _selectedCategory = _userFolders.isNotEmpty ? _userFolders.first : null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Document')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _documentNameController,
                decoration: const InputDecoration(labelText: 'Document Name'),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter a document name' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: _userFolders.map((folder) {
                  return DropdownMenuItem(
                    value: folder,
                    child: Text(folder),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
                validator: (v) {
                  if (v == null ||
                      v.isEmpty ||
                      v == 'No Categories Available') {
                    return 'Select a valid category';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _pickFiles,
                icon: const Icon(Icons.attach_file),
                label: const Text('Select Files'),
              ),
              if (_selectedFiles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _selectedFiles
                        .map((file) => Text('• ${file.name}'))
                        .toList(),
                  ),
                ),
              const SizedBox(height: 24),
              if (_isUploading)
                Column(
                  children: [
                    LinearProgressIndicator(value: _uploadProgress),
                    const SizedBox(height: 8),
                    Text('Uploading: ${(_uploadProgress * 100).toStringAsFixed(0)}%'),
                    const Text('Please wait...'),
                  ],
                )
              else
                ElevatedButton(
                  onPressed: _uploadDocument,
                  child: const Text('Upload Document'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
