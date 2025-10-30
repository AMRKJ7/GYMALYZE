import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/auth_service.dart';
import '../../services/redirect_service.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final RedirectService _redirectService = RedirectService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _rememberMe = false;

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryAccent = const Color(0xFFFF6347); // Vibrant Coral
  final Color _secondaryAccent = const Color(0xFF004D40); // Deep Teal
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _loadUserCredentials();
  }

  Future<void> _loadUserCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final String? email = prefs.getString('remembered_email');
    final String? password = prefs.getString('remembered_password');

    if (email != null && password != null) {
      if (mounted) {
        setState(() {
          _emailController.text = email;
          _passwordController.text = password;
          _rememberMe = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_isLoading) return;

    if (mounted) {
      setState(() => _isLoading = true);
    }

    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();

    if (email.isNotEmpty && password.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      if (_rememberMe) {
        await prefs.setString('remembered_email', email);
        await prefs.setString('remembered_password', password);
      } else {
        await prefs.remove('remembered_email');
        await prefs.remove('remembered_password');
      }

      if (mounted) {
        User? user = await _authService.signInWithEmailPassword(email, password, context);
        if (user != null && mounted) {
          await _redirectService.redirectUser(context, user.uid);
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter both email and password.')));
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
  
  // The build method remains the same
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Logo/Title
                Text(
                  'Gymalyze',
                  style: GoogleFonts.poppins(
                    fontSize: 48, 
                    fontWeight: FontWeight.w700, 
                    color: _primaryAccent, // MODERN DESIGN CHANGE: Use Vibrant Coral
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Welcome Back to Your Progress Hub', // MODERN DESIGN CHANGE: More engaging subtitle
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16.0, color: Colors.black54),
                ),
                const SizedBox(height: 40.0),

                // Text Fields
                _buildTextField(
                  controller: _emailController, 
                  hintText: 'Email', 
                  icon: Icons.person_outline,
                  primaryColor: _primaryAccent,
                  secondaryColor: _secondaryAccent,
                ),
                const SizedBox(height: 20.0),
                _buildTextField(
                  controller: _passwordController, 
                  hintText: 'Password', 
                  icon: Icons.lock_outline, 
                  isPassword: true,
                  primaryColor: _primaryAccent,
                  secondaryColor: _secondaryAccent,
                ),
                const SizedBox(height: 15.0),

                // Options Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SizedBox(
                          height: 24.0, 
                          width: 24.0, 
                          child: Checkbox(
                            value: _rememberMe, 
                            onChanged: (bool? value) => setState(() => _rememberMe = value ?? false), 
                            activeColor: _primaryAccent, // MODERN DESIGN CHANGE: Accent color for checkbox
                          )
                        ),
                        const SizedBox(width: 8),
                        const Text('Remember me', style: TextStyle(color: Colors.black87)),
                      ],
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ForgotPasswordScreen())),
                      child: Text(
                        'Forgot password?', 
                        style: TextStyle(color: _secondaryAccent, fontWeight: FontWeight.bold) // MODERN DESIGN CHANGE: Secondary accent color
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30.0),

                // Login Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _signIn,
                    // MODERN DESIGN CHANGE: Gradient button with strong elevation
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryAccent, 
                      padding: const EdgeInsets.symmetric(vertical: 16.0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                      elevation: 8,
                      shadowColor: _primaryAccent.withOpacity(0.5),
                    ),
                    child: _isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                        : const Text(
                            'Log in', 
                            style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
                          ),
                  ),
                ),
                const SizedBox(height: 40.0),

                // Register Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?", style: TextStyle(color: Colors.grey)),
                    TextButton(
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const RegisterScreen())),
                      child: Text(
                        'Sign Up Now!', 
                        style: TextStyle(fontWeight: FontWeight.bold, color: _primaryAccent) // MODERN DESIGN CHANGE: Accent color
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  // MODERN DESIGN CHANGE: Refined TextField helper widget
  Widget _buildTextField({
    required TextEditingController controller, 
    required String hintText, 
    required IconData icon, 
    required Color primaryColor,
    required Color secondaryColor,
    bool isPassword = false
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isPassword ? TextInputType.text : TextInputType.emailAddress,
      style: const TextStyle(color: Colors.black87), // Ensure text is readable
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(icon, color: secondaryColor.withOpacity(0.8)), // Secondary accent for icons
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
        // Subtle border when enabled
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
        // Vibrant border when focused
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: primaryColor, width: 2.0)),
      ),
    );
  }
}