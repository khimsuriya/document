import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase connection helper
///
/// Replace the placeholder values or provide them via --dart-define
/// or a secure config (flutter_dotenv, CI secrets, etc.). Example:
/// flutter run --dart-define=SUPABASE_URL=https://... --dart-define=SUPABASE_ANON_KEY=key

class SupabaseConnection {
	// Use dart-define to inject real values at build/run time, or replace here directly.
	static const String _supabaseUrl = String.fromEnvironment(
		'SUPABASE_URL',
		defaultValue: 'https://zxxmhaxsndzskpkjnzwf.supabase.co',
	);

	static const String _supabaseAnonKey = String.fromEnvironment(
		'SUPABASE_ANON_KEY',
		defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inp4eG1oYXhzbmR6c2twa2puendmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjIzMjQzNDAsImV4cCI6MjA3NzkwMDM0MH0.4zvu-Xrznjg37AQeT4kjrQSsp-xJNccq4NaWYRuehOs',
	);

	/// Initialize Supabase. Call this once at app startup (e.g. in `main()` before runApp).
	static Future<void> init() async {
		await Supabase.initialize(
			url: _supabaseUrl,
			anonKey: _supabaseAnonKey,
			// You can set additional options here, for example:
			// debug: true,
		);
	}

	/// Short-hand to access the SupabaseClient instance.
	static SupabaseClient get client => Supabase.instance.client;

	/// Convenience getters for auth and storage
	static GoTrueClient get auth => client.auth;
	static dynamic storage(String bucket) => client.storage.from(bucket);
}
