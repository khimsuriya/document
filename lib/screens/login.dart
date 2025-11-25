import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:douc_safe/supabase_services/connection.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final email = emailController.text.trim();
    final password = passwordController.text;
    setState(() => _loading = true);

    final supabase = SupabaseConnection.client;

    try {
      // Try to sign in first
      try {
        final res = await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (res.user != null) {
          await _createUserFolderIfNotExists(res.user!.id);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Login successful!")),
            );
            Navigator.pushReplacementNamed(context, '/home');
          }
          return;
        }
      } on AuthException catch (e) {
        // If user doesn't exist, try signing up
        if (e.message.toLowerCase().contains('invalid')) {
          final signUpRes = await supabase.auth.signUp(
            email: email,
            password: password,
            emailRedirectTo: null, // Explicitly disable email confirmation redirect
          );

          if (signUpRes.user != null) {
            await _createUserFolderIfNotExists(signUpRes.user!.id);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Account created and signed in!")),
              );
              Navigator.pushReplacementNamed(context, '/home');
            }
            return;
          }
        }
        // Show the error message from Supabase
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// ✅ Creates a user folder in Supabase Storage using their UUID
  Future<void> _createUserFolderIfNotExists(String userId) async {
    final bucket = 'collegerkuse';
    final folderPath = '$userId/';
    
    try {
      final storage = SupabaseConnection.client.storage.from(bucket);

      // Check if main folder already exists
      final existing = await storage.list(path: folderPath);
      if (existing.isNotEmpty) {
        print('📁 User folder already exists for user $userId');
        return;
      }

      // List of category folders to create
      final categories = [
        'ID Proofs',
        'Academic',
        'Medical',
        'Finance',
        'Vehicles',
        'Others'
      ];

      // Create category folders
      for (final category in categories) {
        final categoryPath = '$folderPath$category/';
        final placeholderPath = '$categoryPath.folder';
        final placeholderContent = 'Category folder: $category';

        await storage.uploadBinary(
          placeholderPath,
          Uint8List.fromList(placeholderContent.codeUnits),
          fileOptions: const FileOptions(contentType: 'text/plain'),
        );

        print('✅ Created category folder: $category for user $userId');
      }

      print('✅ All category folders created successfully for user $userId');
    } on StorageException catch (se) {
      print('❌ Storage error creating folder for $userId: ${se.message}');
    } catch (e) {
      print('⚠️ Unexpected error creating user folder: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Sign In',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                const SizedBox(height: 30),

                // Email Field
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email, color: Colors.teal),
                    labelStyle: TextStyle(color: Colors.teal),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.teal),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.teal),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter your email';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                // Password Field
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock, color: Colors.teal),
                    labelStyle: TextStyle(color: Colors.teal),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.teal),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.teal),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter your password';
                    if (value.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                ),
                const SizedBox(height: 25),

                // Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _loading ? null : _login,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                    child: Text(
                      _loading ? 'Please wait...' : 'Sign up / Sign in',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
                TextButton(
  onPressed: () => Navigator.pushNamed(context, '/forgotPassword'),
  child: const Text('Forgot Password?', style: TextStyle(color: Colors.teal)),
),

                if (_loading) const SizedBox(height: 15),
                if (_loading) const CircularProgressIndicator(color: Colors.teal),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
