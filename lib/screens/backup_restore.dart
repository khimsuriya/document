import 'package:flutter/material.dart';

class BackupRestoreScreen extends StatelessWidget {
  const BackupRestoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Backup & Restore')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.cloud_upload, color: Colors.teal),
              title: Text('Backup to Cloud'),
              subtitle: Text('Backup all your documents securely to cloud'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: Text('Backup' , style:TextStyle( color: Colors.teal)),
              ),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.restore, color: Colors.teal),
              title: Text('Restore from Backup'),
              subtitle: Text('Restore your previous documents from cloud'),
              trailing: ElevatedButton(
                onPressed: () {},
                child: Text('Restore', style:TextStyle( color: Colors.teal)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
