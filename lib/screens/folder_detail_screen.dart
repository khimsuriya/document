import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:douc_safe/supabase_services/connection.dart';
import 'package:open_filex/open_filex.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:permission_handler/permission_handler.dart';

class FolderDetailScreen extends StatefulWidget {
  final String folderName;
  final String userId;
  final String bucketName;

  const FolderDetailScreen({
    super.key,
    required this.folderName,
    required this.userId,
    required this.bucketName,
  });

  @override
  State<FolderDetailScreen> createState() => _FolderDetailScreenState();
}

class _FolderDetailScreenState extends State<FolderDetailScreen> {
  List<FileObject> _files = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  // ✅ Load files list from Supabase
  Future<void> _loadFiles() async {
    setState(() => _loading = true);
    try {
      final storage = SupabaseConnection.client.storage.from(widget.bucketName);
      final path = '${widget.userId}/${widget.folderName}/';
      final files = await storage.list(path: path);
      setState(() => _files = files);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error loading files: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  // ✅ Check and request permissions (Android 13–15)
  Future<bool> _checkPermission() async {
    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.isGranted) return true;
      var status = await Permission.manageExternalStorage.request();
      return status.isGranted;
    }
    return true;
  }

  // ✅ Download file to /storage/emulated/0/DocuSafe/
  Future<void> _downloadFile(FileObject file) async {
    final hasPermission = await _checkPermission();
    if (!hasPermission) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Storage permission denied')),
      );
      return;
    }

    try {
      setState(() => _loading = true);

      final storage = SupabaseConnection.client.storage.from(widget.bucketName);
      final path = '${widget.userId}/${widget.folderName}/${file.name}';
      final data = await storage.download(path);

      final dir = Directory('/storage/emulated/0/DocuSafe');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      final localFile = File('${dir.path}/${file.name.split('/').last}');
      await localFile.writeAsBytes(data);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File saved to ${localFile.path}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Download error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  // ✅ View file (online or downloaded)
  Future<void> _viewFile(FileObject file) async {
    try {
      final storage = SupabaseConnection.client.storage.from(widget.bucketName);
      final path = '${widget.userId}/${widget.folderName}/${file.name}';
      final url = await storage.createSignedUrl(path, 60 * 60);

      if (file.name.endsWith('.jpg') ||
          file.name.endsWith('.jpeg') ||
          file.name.endsWith('.png')) {
        // Image preview
        showDialog(
          context: context,
          builder: (_) => Dialog(
            child: CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.contain,
              placeholder: (_, __) => const Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
        );
      } else if (file.name.endsWith('.pdf')) {
        // Open PDF in external viewer
        final tempDir = await Directory.systemTemp.createTemp();
        final localFile = File('${tempDir.path}/${file.name}');
        final bytes = await storage.download(path);
        await localFile.writeAsBytes(bytes);
        await OpenFilex.open(localFile.path);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unsupported file type')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error viewing: $e')));
    }
  }

  // ✅ Delete file
  Future<void> _deleteFile(FileObject file) async {
    try {
      final storage = SupabaseConnection.client.storage.from(widget.bucketName);
      final path = '${widget.userId}/${widget.folderName}/${file.name}';
      await storage.remove([path]);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${file.name} deleted')));
      _loadFiles();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error deleting: $e')));
    }
  }

  // ✅ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.folderName),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _files.isEmpty
              ? const Center(child: Text('No files found'))
              : ListView.builder(
                  itemCount: _files.length,
                  itemBuilder: (context, index) {
                    final file = _files[index];
                    return ListTile(
                      leading: Icon(
                        file.name.endsWith('.pdf')
                            ? Icons.picture_as_pdf
                            : Icons.image,
                        color: Colors.teal,
                      ),
                      title: Text(file.name),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.download),
                            color: Colors.green,
                            tooltip: 'Download File',
                            onPressed: () => _downloadFile(file),
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_red_eye),
                            color: Colors.blue,
                            tooltip: 'View File',
                            onPressed: () => _viewFile(file),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            color: Colors.red,
                            tooltip: 'Delete File',
                            onPressed: () => _deleteFile(file),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
