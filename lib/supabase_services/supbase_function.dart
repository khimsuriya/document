import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<bool> createUserSubFolder(String folderName) async {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user == null) {
    print('⚠️ No user logged in.');
    return false;
  }

  final bucket = 'collegerkuse';
  final folderPath = '${user.id}/$folderName/';
  final placeholderPath = '${folderPath}placeholder.txt';
  final placeholderContent = 'Subfolder placeholder for $folderName';

  try {
    // Check if folder already exists
    final existing = await supabase.storage.from(bucket).list(path: folderPath);
    if (existing.isNotEmpty) {
      print('📁 Folder already exists: $folderName');
      return false;
    }

    // Create new folder by uploading placeholder
    await supabase.storage.from(bucket).uploadBinary(
      placeholderPath,
      Uint8List.fromList(placeholderContent.codeUnits),
      fileOptions: const FileOptions(contentType: 'text/plain'),
    );

    print('✅ Folder created successfully: $folderName');
    return true;
  } on StorageException catch (e) {
    print('❌ Storage error: ${e.message}');
    return false;
  } catch (e) {
    print('⚠️ Unexpected error: $e');
    return false;
  }
}
