import 'package:flutter/material.dart';

class RemindersScreen extends StatelessWidget {
  final TextEditingController reminderTitle = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Set Reminder')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: reminderTitle,
              decoration: InputDecoration(labelText: 'Reminder Title'),
            ),
            SizedBox(height: 12),
            TextField(
              controller: dateController,
              decoration: InputDecoration(labelText: 'Reminder Date'),
              onTap: () async {
                FocusScope.of(context).requestFocus(FocusNode());
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2022),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  dateController.text = picked.toLocal().toString().split(' ')[0];
                }
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Save Reminder'),
            )
          ],
        ),
      ),
    );
  }
}
