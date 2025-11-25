import 'package:flutter/material.dart';

class ProfileSwitchScreen extends StatelessWidget {
  final List<String> profiles = ['Me', 'Dad', 'Mom', 'Brother'];

  // const ProfileSwitchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Switch Profile')),
      body: ListView.builder(
        itemCount: profiles.length,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(Icons.person),
            title: Text(profiles[index]),
            trailing: ElevatedButton(
              onPressed: () {},
              child: Text('Switch'),
            ),
          );
        },
      ),
    );
  }
}
