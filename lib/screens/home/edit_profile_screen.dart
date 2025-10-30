import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../widgets/custom_searchable_dropdown.dart';
import '../../data/countries_data.dart';
import '../../services/firestore_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;
  late TextEditingController _dobController;
  String? _selectedCountry;
  String? _selectedCity;
  List<String> _cities = [];
  File? _imageFile;
  String? _networkImageUrl;
  bool _isUploading = false;

  final ImagePicker _picker = ImagePicker();
  final FirestoreService _firestoreService = FirestoreService();
  final _user = FirebaseAuth.instance.currentUser!;

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    // Pre-fill all controllers with the user's current data
    _usernameController = TextEditingController(text: widget.userData['username'] ?? '');
    _phoneController = TextEditingController(text: widget.userData['phone'] ?? '');
    _addressController = TextEditingController(text: widget.userData['address'] ?? '');
    _dobController = TextEditingController(text: widget.userData['dateOfBirth'] ?? '');
    
    _selectedCountry = widget.userData['country'];
    if (_selectedCountry != null && countriesData.containsKey(_selectedCountry)) {
      _cities = countriesData[_selectedCountry]!;
    }
    _selectedCity = widget.userData['city'];
    _networkImageUrl = widget.userData['profilePictureUrl'];
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      setState(() { _imageFile = File(pickedFile.path); });
    }
  }

  Future<void> _saveChanges() async {
    if (_isUploading) return;
    setState(() => _isUploading = true);
    String? uploadedImageUrl;
    if (_imageFile != null) {
      try {
        final ref = FirebaseStorage.instance.ref().child('profile_pictures').child('${_user.uid}.jpg');
        await ref.putFile(_imageFile!);
        uploadedImageUrl = await ref.getDownloadURL();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to upload image.")));
        setState(() => _isUploading = false);
        return;
      }
    }
    final Map<String, dynamic> updatedData = {
      'username': _usernameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'address': _addressController.text.trim(),
      'dateOfBirth': _dobController.text.trim(),
      'country': _selectedCountry,
      'city': _selectedCity,
      if (uploadedImageUrl != null) 'profilePictureUrl': uploadedImageUrl,
    };
    await _firestoreService.updateUserProfile(_user.uid, updatedData);
    setState(() => _isUploading = false);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Profile Picture Section
            Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: _primaryColor.withOpacity(0.1),
                  backgroundImage: _imageFile != null
                      ? FileImage(_imageFile!) as ImageProvider
                      : (_networkImageUrl != null && _networkImageUrl!.isNotEmpty
                          ? CachedNetworkImageProvider(_networkImageUrl!)
                          : null),
                  child: (_imageFile == null && (_networkImageUrl == null || _networkImageUrl!.isEmpty))
                      ? Icon(Icons.person, size: 60, color: _primaryColor)
                      : null,
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: CircleAvatar(
                    radius: 20, 
                    backgroundColor: _accentColor, // Vibrant Coral
                    child: IconButton(
                      icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                      onPressed: _pickImage,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // MODERN TEXT FIELDS
            _buildTextField(label: 'Username', controller: _usernameController, icon: Icons.person_outline),
            const SizedBox(height: 20),
            _buildDateField(context),
            const SizedBox(height: 20),
            
            // FIXED: Removed accentColor property
            CustomSearchableDropdown(
              label: 'Country',
              items: countriesData.keys.toList(),
              selectedValue: _selectedCountry,
              onChanged: (newValue) {
                setState(() {
                  _selectedCountry = newValue;
                  _selectedCity = null;
                  _cities = countriesData[newValue] ?? [];
                });
              },
            ),
            const SizedBox(height: 20),
            
            // FIXED: Removed accentColor property
            CustomSearchableDropdown(
              label: 'City',
              items: _cities,
              selectedValue: _selectedCity,
              onChanged: (newValue) => setState(() => _selectedCity = newValue),
            ),
            const SizedBox(height: 20),
            
            _buildTextField(label: 'Phone Number', controller: _phoneController, keyboardType: TextInputType.phone, icon: Icons.phone_outlined),
            const SizedBox(height: 20),
            
            _buildTextField(label: 'Address', controller: _addressController, icon: Icons.home_outlined),
            
            const SizedBox(height: 40),
            
            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor, // Vibrant Coral
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Changes', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- MODERNIZED HELPER WIDGETS ---
  
  Widget _buildTextField({
    required String label, 
    required TextEditingController controller, 
    TextInputType? keyboardType, 
    required IconData icon
  }) {
    return TextFormField(
      controller: controller, 
      keyboardType: keyboardType, 
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label, 
        prefixIcon: Icon(icon, color: _primaryColor.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _accentColor, width: 2.0)),
      ),
    );
  }

  Widget _buildDateField(BuildContext context) {
    return TextFormField(
      controller: _dobController,
      readOnly: true,
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: 'Date of Birth', 
        prefixIcon: Icon(Icons.cake_outlined, color: _primaryColor.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _accentColor, width: 2.0)),
      ),
      onTap: () async {
        final DateTime? pickedDate = await showDatePicker(
          context: context, 
          initialDate: DateTime.now(), 
          firstDate: DateTime(1900), 
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: ThemeData.light().copyWith(
                colorScheme: ColorScheme.light(primary: _accentColor, onPrimary: Colors.white),
              ),
              child: child!,
            );
          },
        );
        if (pickedDate != null) {
          if (mounted) _dobController.text = DateFormat('yyyy-MM-dd').format(pickedDate);
        }
      },
    );
  }
}