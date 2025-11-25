import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:douc_safe/supabase_services/connection.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController currentPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool _isLoading = false;

  // 👁️ Visibility toggles
  bool _showCurrentPassword = false;
  bool _showNewPassword = false;
  bool _showConfirmPassword = false;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = SupabaseConnection.client.auth.currentUser;
      if (user == null || user.email == null) {
        throw Exception("No user is currently signed in.");
      }

      final email = user.email!;
      final currentPassword = currentPasswordController.text.trim();
      final newPassword = newPasswordController.text.trim();

      // 🔹 Step 1: Verify current password by re-signing in
      final signInResponse = await SupabaseConnection.client.auth.signInWithPassword(
        email: email,
        password: currentPassword,
      );

      if (signInResponse.user == null) {
        throw AuthException("Current password is incorrect.");
      }

      // 🔹 Step 2: Update password
      await SupabaseConnection.client.auth.updateUser(
        UserAttributes(password: newPassword),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Password changed successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.message}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Unexpected error: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _passwordInputDecoration({
    required String label,
    required bool visible,
    required VoidCallback onToggle,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.teal),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.teal),
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.teal),
      ),
      suffixIcon: IconButton(
        icon: Icon(
          visible ? Icons.visibility_off : Icons.visibility,
          color: Colors.teal,
        ),
        onPressed: onToggle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Current Password
              TextFormField(
                controller: currentPasswordController,
                obscureText: !_showCurrentPassword,
                decoration: _passwordInputDecoration(
                  label: 'Current Password',
                  visible: _showCurrentPassword,
                  onToggle: () {
                    setState(() => _showCurrentPassword = !_showCurrentPassword);
                  },
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter your current password' : null,
              ),
              const SizedBox(height: 16),

              // New Password
              TextFormField(
                controller: newPasswordController,
                obscureText: !_showNewPassword,
                decoration: _passwordInputDecoration(
                  label: 'New Password',
                  visible: _showNewPassword,
                  onToggle: () {
                    setState(() => _showNewPassword = !_showNewPassword);
                  },
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter your new password';
                  if (value.length < 6) return 'Password must be at least 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Confirm Password
              TextFormField(
                controller: confirmPasswordController,
                obscureText: !_showConfirmPassword,
                decoration: _passwordInputDecoration(
                  label: 'Confirm Password',
                  visible: _showConfirmPassword,
                  onToggle: () {
                    setState(() => _showConfirmPassword = !_showConfirmPassword);
                  },
                ),
                validator: (value) {
                  if (value != newPasswordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 30),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _changePassword,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          'Change Password',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
