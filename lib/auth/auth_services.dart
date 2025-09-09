import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Sign in
  Future<AuthResponse> signInWithPasswordAndEmail(
    String email,
    String password,
  ) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign up with full name
  Future<AuthResponse> signUpWithEmailPassword(
    String email,
    String password,
    String fullName, // ✅ new parameter
  ) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName, // ✅ stored in user_metadata
      },
    );
  }

  // Sign out
  Future<void> signOut() async {
    return await _supabase.auth.signOut();
  }

  // Get current user email
  String? getCurrentUserEmail() {
    final session = _supabase.auth.currentSession;
    final user = session?.user;
    return user?.email;
  }

  // ✅ Get current user full name
  String? getCurrentUserFullName() {
    final session = _supabase.auth.currentSession;
    final user = session?.user;
    return user!.userMetadata?['full_name'];
  }

  String? getCurrentUserUid() {
    final session = _supabase.auth.currentSession;
    final user = session?.user;
    return user?.id;
  }
}
