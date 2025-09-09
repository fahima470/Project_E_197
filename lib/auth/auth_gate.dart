import 'package:flutter/material.dart';
import 'package:memorymap_project/pages/home_page.dart';
import 'package:memorymap_project/pages/signin_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Show loading indicator while waiting for auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = Supabase.instance.client.auth.currentSession;

        if (session == null) {
          return const LoginPage(); // not logged in
        } else {
          return const HomePage(); // logged in
        }
      },
    );
  }
}
