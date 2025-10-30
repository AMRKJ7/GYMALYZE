import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
// ✅ Corrected path – make sure file exists at lib/screens/auth/login_screen.dart
import 'screens/auth/login_screen.dart';
// ✅ Corrected path – make sure file exists at lib/services/redirect_service.dart
import 'services/redirect_service.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasData) {
          // ✅ Correct: call RedirectService
          return FutureBuilder(
            future: RedirectService().redirectUser(context, snapshot.data!.uid),
            builder: (context, _) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            },
          );
        }

        // ✅ Correct: Show LoginScreen if user not logged in
  return const LoginScreen();
      },
    );
  }
}
