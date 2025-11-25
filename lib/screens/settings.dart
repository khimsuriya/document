import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:douc_safe/supabase_services/connection.dart'; // ✅ Import your Supabase connection file

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isPdfEnabled = false;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final pdfEnabled = prefs.getBool('upload_as_pdf') ?? false;
    setState(() => isPdfEnabled = pdfEnabled);
  }

  Future<void> _togglePdfUpload(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => isPdfEnabled = value);
    await prefs.setBool('upload_as_pdf', value);
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    try {
      await SupabaseConnection.client.auth.signOut(); // ✅ Log out from Supabase

      if (mounted) {
        // Optional: clear local settings
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        // Navigate back to login
        Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSwitchTile(
            icon: Icons.picture_as_pdf,
            title: 'Upload all Docs as PDF',
            value: isPdfEnabled,
            onChanged: _togglePdfUpload,
          ),
          const Divider(),
          _buildNavigationTile(
            icon: Icons.lock_reset,
            title: 'Change Password',
            onTap: () => Navigator.pushNamed(context, '/changePassword'),
          ),
          _isLoggingOut
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                )
              : _buildNavigationTile(
                  icon: Icons.logout,
                  title: 'Logout',
                  onTap: _logout,
                ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(title),
      trailing: Switch(
        value: value,
        onChanged: (val) => onChanged(val),
        activeColor: Colors.teal,
      ),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(title),
      onTap: onTap,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
    );
  }
}
