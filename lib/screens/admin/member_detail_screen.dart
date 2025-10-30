import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

// This import is for the screen we will navigate to
import 'admin_member_progress_screen.dart';

class MemberDetailScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const MemberDetailScreen({super.key, required this.userData});

  // MODERN DESIGN CHANGE: New Colors
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    // All of your data extraction logic is correct
    final String username = userData['username'] ?? 'N/A';
    final String email = userData['email'] ?? 'N/A';
    final String? profilePicUrl = userData['profilePictureUrl'];
    final String country = userData['country'] ?? 'N/A';
    final String city = userData['city'] ?? 'N/A';
    final String dob = userData['dateOfBirth'] ?? 'N/A';
    final String gender = userData['gender'] ?? 'N/A';
    final String phone = userData['phone'] ?? 'N/A';
    final String address = userData['address'] ?? 'N/A';

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(username),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // MODERN DESIGN CHANGE: Profile Card wrapper
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: _primaryColor.withOpacity(0.2),
                      backgroundImage: profilePicUrl != null ? CachedNetworkImageProvider(profilePicUrl) : null,
                      child: profilePicUrl == null ? Icon(Icons.person, size: 60, color: _primaryColor) : null,
                    ),
                    const SizedBox(height: 15),
                    Text(username, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                    Text(email, style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // MODERN DESIGN CHANGE: Details Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Contact & Personal Info', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _primaryColor)),
                    const Divider(height: 25),
                    _buildDetailRow('Gender', gender),
                    _buildDetailRow('Date of Birth', dob),
                    _buildDetailRow('Phone', phone),
                    _buildDetailRow('Address', address),
                    _buildDetailRow('Country', country),
                    _buildDetailRow('City', city),
                  ],
                ),
              ),
            ),

            // --- View Workout History Button ---
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.show_chart_rounded),
              label: const Text('View Workout History'),
              // MODERN DESIGN CHANGE: Use Vibrant Coral as the accent color
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
                textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                // Navigate to the AdminMemberProgressScreen when the button is pressed
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AdminMemberProgressScreen(
                      userId: userData['uid'],
                      username: username,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Refined Detail Row
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Label is a subtle grey
          Text(label, style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
          const SizedBox(width: 16),
          // Value is bold
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}