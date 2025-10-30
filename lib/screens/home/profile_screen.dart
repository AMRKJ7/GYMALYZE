import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../services/auth_service.dart';
import '../../widgets/profile_menu_item.dart'; // Assume this widget is now available
import 'change_password_screen.dart'; 
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    
    // Safety check for user object
    if (user == null) {
      return Scaffold(
        backgroundColor: _backgroundColor,
        appBar: AppBar(title: const Text('My Profile'), backgroundColor: _primaryColor, foregroundColor: Colors.white),
        body: const Center(child: Text("User not logged in.")),
      );
    }

    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false, 
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      // Use a StreamBuilder to get LIVE updates of user data
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _accentColor));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("User data not found."));
          }
          
          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final String username = userData['username'] ?? 'No Name';
          final String email = userData['email'] ?? 'No Email';
          final String? profilePicUrl = userData['profilePictureUrl'];

          return SingleChildScrollView(
            child: Column(
              children: [
                // MODERN DESIGN CHANGE: Profile Card Area
                Container(
                  color: Colors.white,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Column(
                    children: [
                      // Display Profile Picture
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: _primaryColor.withOpacity(0.1),
                        backgroundImage: profilePicUrl != null ? CachedNetworkImageProvider(profilePicUrl) : null,
                        child: profilePicUrl == null ? Icon(Icons.person, size: 60, color: _primaryColor) : null,
                      ),
                      const SizedBox(height: 15),
                      Text(username, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _primaryColor)),
                      const SizedBox(height: 5),
                      Text(email, style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                
                // Account Settings Group
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 15, top: 15, bottom: 5),
                        child: Text('Account Settings', style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                      ),
                      ProfileMenuItem(
                        title: 'Edit Profile',
                        icon: Icons.edit_outlined,
                        // FIXED: Removed iconColor: _accentColor,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => EditProfileScreen(userData: userData)),
                          );
                        },
                      ),
                      const Divider(height: 0, indent: 15, endIndent: 15),
                      ProfileMenuItem(
                        title: 'Change Password',
                        icon: Icons.lock_reset_outlined,
                        // FIXED: Removed iconColor: _primaryColor,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                
                // Sign Out Button Group
                Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: ProfileMenuItem(
                    title: 'Sign Out',
                    icon: Icons.logout_outlined,
                    // FIXED: Removed iconColor: Colors.red.shade600,
                    isDestructive: true,
                    onTap: () => AuthService().signOut(context),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}