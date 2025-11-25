// lib/main.dart
import 'package:douc_safe/screens/add_document_screen.dart';
import 'package:douc_safe/screens/backup_restore.dart';
import 'package:douc_safe/screens/document_detail.dart';
import 'package:douc_safe/screens/forgetPassword.dart';
import 'package:douc_safe/screens/home.dart';
import 'package:douc_safe/screens/login.dart';
import 'package:douc_safe/screens/reminders.dart';
import 'package:douc_safe/screens/search_filter.dart';
import 'package:douc_safe/screens/settings.dart';
import 'package:douc_safe/screens/splash.dart';
import 'package:douc_safe/screens/docu_category.dart';
import 'package:flutter/material.dart';
import 'package:douc_safe/supabase_services/connection.dart';
import 'package:douc_safe/screens/change_pwd.dart';
import 'package:douc_safe/screens/change_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// REMOVED: all 'flutter_downloader' imports and callbacks

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConnection.init();
  
  // REMOVED: All flutter_downloader initialization code that caused the crash.

  final initialUser = SupabaseConnection.client.auth.currentUser;
  
  runApp(MyApp(initialUser: initialUser));
}

class MyApp extends StatelessWidget {
  final User? initialUser;
  const MyApp({super.key, this.initialUser});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocuSafe',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      initialRoute: initialUser != null ? '/home' : '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
         '/forgotPassword': (context) => ForgotPasswordScreen(),
        '/home': (context) => HomeScreen(),
        '/addDocumentScreen': (context) => AddDocumentScreen(),
        '/documentDetail': (context) => DocumentDetailScreen(title: "Aadhar Card",
      category: "ID Proof",
      notes: "Uploaded from phone gallery",), 
        '/reminders': (context) => RemindersScreen(),
        '/settings': (context) => SettingsScreen(),
        '/changeProfile': (context) => const ChangeProfileScreen(),
        '/changePassword': (context) => const ChangePasswordScreen(),
        '/backup': (context) => BackupRestoreScreen(),
        '/search': (context) => SearchFilterScreen(),
        '/idProofs': (context) => DocumentCategoryPage(categoryName: "ID Proofs"),
        '/academic': (context) => DocumentCategoryPage(categoryName: "Academic"),
        '/medical': (context) => DocumentCategoryPage(categoryName: "Medical"),
        '/finance': (context) => DocumentCategoryPage(categoryName: "Finance"),
        '/vehicles': (context) => DocumentCategoryPage(categoryName: "Vehicles"),
        '/others': (context) => DocumentCategoryPage(categoryName: "Others"),
      },
    );
  }
}