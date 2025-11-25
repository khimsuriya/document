import 'package:flutter/material.dart';
import 'package:douc_safe/supabase_services/connection.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Check for existing session after showing splash for 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      final user = SupabaseConnection.client.auth.currentUser;
      if (context.mounted) {
        Navigator.pushReplacementNamed(
          context,
          user != null ? '/home' : '/login',
        );
      }
    });

    return Scaffold(
      body: Center(
        child: Text(
          'DocuSafe',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.teal,
          ),
        ),
      ),
    );
  }
}
