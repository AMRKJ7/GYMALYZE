import 'package:flutter/material.dart';
// Use a relative path for the service file
import '../../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();

  // MODERN DESIGN CHANGE: Color Palette (DEFINED HERE)
  final Color _primaryAccent = const Color(0xFFFF6347); // Vibrant Coral
  final Color _secondaryAccent = const Color(0xFF004D40); // Deep Teal
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendResetEmail() {
    final email = _emailController.text.trim();
    if (email.isNotEmpty) {
      _authService.sendPasswordResetEmail(email, context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter your email address.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // Background color
      appBar: AppBar(
        title: const Text('Reset Password'),
        backgroundColor: _secondaryAccent, // Secondary accent for app bar
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Icon to emphasize the action
            Icon(Icons.lock_reset_rounded, size: 80, color: _primaryAccent),
            const SizedBox(height: 30),
            
            const Text(
              'Enter your registered email address below to receive a password reset link.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 30),

            // Text Field (using the modern style)
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Email Address',
                // MODERN DESIGN CHANGE: Use new input styles and colors
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
                prefixIcon: Icon(Icons.email_outlined, color: _secondaryAccent.withOpacity(0.8)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _primaryAccent, width: 2.0)),
              ),
            ),
            const SizedBox(height: 30.0),

            // Send Button
            ElevatedButton(
              onPressed: _sendResetEmail,
              // MODERN DESIGN CHANGE: Use the primary accent color
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryAccent, 
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                elevation: 5,
                shadowColor: _primaryAccent.withOpacity(0.4),
              ),
              child: const Text('Send Reset Link', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}