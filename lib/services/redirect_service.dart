import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/main_screen.dart';

class RedirectService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> redirectUser(BuildContext context, String userId) async {
    // Get the user's document from Firestore
    final DocumentSnapshot userDoc = await _db.collection('users').doc(userId).get();

    if (userDoc.exists) {
      final userData = userDoc.data() as Map<String, dynamic>?;
      // Check if the role is 'admin'
      if (userData?['role'] == 'admin') {
        // Navigate to Admin Dashboard and remove all previous screens from the stack
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
          (Route<dynamic> route) => false,
        );
      } else {
        // Navigate to Member Dashboard
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const MainScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } else {
      // If for some reason the user document doesn't exist, default to member dashboard
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainScreen()),
        (Route<dynamic> route) => false,
      );
    }
  }
}