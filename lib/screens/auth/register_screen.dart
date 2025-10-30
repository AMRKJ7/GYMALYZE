import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../widgets/custom_searchable_dropdown.dart'; 
import '../../data/countries_data.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _reenterPasswordController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  String _selectedGender = 'Male';
  String? _selectedCountry;
  String? _selectedCity;
  List<String> _cities = [];

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryAccent = const Color(0xFFFF6347); // Vibrant Coral
  final Color _secondaryAccent = const Color(0xFF004D40); // Deep Teal
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _reenterPasswordController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
  
  void _signUp() async {
    // Gather all data
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String reenterPassword = _reenterPasswordController.text.trim();
    String username = _usernameController.text.trim();
    String dob = _dobController.text.trim();
    String phone = _phoneController.text.trim();
    String address = _addressController.text.trim();

    // Validation
    if (username.isEmpty || email.isEmpty || password.isEmpty || _selectedCountry == null || phone.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all required (*) fields.")));
      return;
    }
    if (password != reenterPassword) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Passwords do not match!")));
      return;
    }

    // Call service with all data
    User? user = await _authService.signUpWithEmailPassword(
      email: email, password: password, username: username,
      country: _selectedCountry!, city: _selectedCity ?? 'Not specified',
      dob: dob, gender: _selectedGender,
      phone: phone, address: address, // Pass the new data
      context: context,
    );
    
    if (user != null && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      appBar: AppBar(
        backgroundColor: _secondaryAccent, // MODERN DESIGN CHANGE: Secondary accent for app bar
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold)), // MODERN DESIGN CHANGE: Updated title
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Section Title
              Text('Personal Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _secondaryAccent)),
              const Divider(color: Colors.grey, height: 25),
              
              _buildTextField(label: 'Username *', controller: _usernameController, icon: Icons.person_outline),
              const SizedBox(height: 16),
              
              _buildTextField(label: 'Phone number *', controller: _phoneController, keyboardType: TextInputType.phone, icon: Icons.phone_outlined),
              const SizedBox(height: 16),
              
              _buildTextField(label: 'Email *', controller: _emailController, keyboardType: TextInputType.emailAddress, icon: Icons.email_outlined),
              const SizedBox(height: 16),

              // Country Dropdown
              CustomSearchableDropdown(
                label: 'Country *',
                items: countriesData.keys.toList(),
                selectedValue: _selectedCountry,
                onChanged: (newValue) {
                  setState(() {
                    _selectedCountry = newValue;
                    _selectedCity = null;
                    _cities = countriesData[newValue] ?? [];
                  });
                },
                // FIXED: Removed accentColor property
              ),
              const SizedBox(height: 16),

              // Gender
              _buildGenderRadio(),
              const SizedBox(height: 16),

              // Date of Birth
              _buildDateField(context),
              const SizedBox(height: 30),

              // Section Title
              Text('Security Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _secondaryAccent)),
              const Divider(color: Colors.grey, height: 25),

              _buildTextField(label: 'Password *', controller: _passwordController, obscureText: true, icon: Icons.lock_outline),
              const SizedBox(height: 16),
              _buildTextField(label: 'Re-enter Password *', controller: _reenterPasswordController, obscureText: true, icon: Icons.lock_reset_outlined),
              const SizedBox(height: 30),
              
              // Section Title
              Text('Optional Address', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _secondaryAccent)),
              const Divider(color: Colors.grey, height: 25),
              
              _buildTextField(label: 'Address', controller: _addressController, icon: Icons.home_outlined),
              const SizedBox(height: 16),
              
              // City Dropdown
              CustomSearchableDropdown(
                label: 'City (Optional)',
                items: _cities,
                selectedValue: _selectedCity,
                onChanged: (newValue) {
                  setState(() {
                    _selectedCity = newValue;
                  });
                },
                // FIXED: Removed accentColor property
              ),

              const SizedBox(height: 40),
              
              // Register Button
              ElevatedButton(
                onPressed: _signUp,
                // MODERN DESIGN CHANGE: Use the primary accent color
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), // More modern square/round
                  elevation: 5,
                  shadowColor: _primaryAccent.withOpacity(0.4),
                ),
                child: const Text('Create My Account', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Refined TextField helper
  Widget _buildTextField({
    required String label, 
    TextEditingController? controller, 
    bool obscureText = false, 
    TextInputType? keyboardType,
    required IconData icon, // Added icon
  }) {
    // Determine input type default if not specified
    final inputType = keyboardType ?? (obscureText ? TextInputType.text : TextInputType.text);

    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: inputType,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: _secondaryAccent.withOpacity(0.7)), // Icon with secondary accent
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _primaryAccent, width: 2.0)),
      ),
    );
  }
  
  // MODERN DESIGN CHANGE: Refined Date Field
  Widget _buildDateField(BuildContext context) {
    return TextFormField(
      controller: _dobController,
      readOnly: true,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: 'Choose Date of Birth',
        prefixIcon: Icon(Icons.cake_outlined, color: _secondaryAccent.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _primaryAccent, width: 2.0)),
      ),
      onTap: () async {
        final DateTime? pickedDate = await showDatePicker(
          context: context, 
          initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)), // Default to 18 years ago
          firstDate: DateTime(1900), 
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              // Theme the DatePicker to match the app's style
              data: ThemeData.light().copyWith(
                colorScheme: ColorScheme.light(primary: _primaryAccent, onPrimary: Colors.white),
                dialogBackgroundColor: Colors.white,
              ),
              child: child!,
            );
          },
        );
        if (pickedDate != null) {
          String formattedDate = DateFormat('yyyy-MM-dd').format(pickedDate);
          if (mounted) setState(() => _dobController.text = formattedDate);
        }
      },
    );
  }

  // MODERN DESIGN CHANGE: Refined Gender Radio
  Widget _buildGenderRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gender', style: TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500)),
        Row(
          children: [
            Expanded(
              child: ListTile(
                title: const Text('Male'),
                leading: Radio<String>(
                  value: 'Male', 
                  groupValue: _selectedGender, 
                  onChanged: (value) => setState(() => _selectedGender = value!), 
                  activeColor: _primaryAccent,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            Expanded(
              child: ListTile(
                title: const Text('Female'),
                leading: Radio<String>(
                  value: 'Female', 
                  groupValue: _selectedGender, 
                  onChanged: (value) => setState(() => _selectedGender = value!), 
                  activeColor: _primaryAccent,
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }
}