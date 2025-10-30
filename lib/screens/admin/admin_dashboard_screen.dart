import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../widgets/menu_card.dart'; // We'll reuse the modern MenuCard
import 'feedback_summary_screen.dart';
import 'reports_screen.dart';
import 'members_list_screen.dart'; // MODERN DESIGN CHANGE: Using the actual Members List Screen

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  // MODERN DESIGN CHANGE: New Colors
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Admin Dashboard'),
        backgroundColor: _primaryColor, // MODERN DESIGN CHANGE: App Bar color
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => AuthService().signOut(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Management Tools',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: _primaryColor),
            ),
            const SizedBox(height: 20),
            // MODERN DESIGN CHANGE: Gradients updated to match the new color scheme
            MenuCard(
              title: 'Feedback Summary',
              subtitle: 'Review and reply to member feedback',
              icon: Icons.feedback_outlined,
              gradient: LinearGradient(colors: [_accentColor.withOpacity(0.7), _accentColor]), // Vibrant Coral Gradient
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const FeedbackSummaryScreen())),
            ),
            const SizedBox(height: 15),
            MenuCard(
              title: 'Reports & Analytics',
              subtitle: 'View user growth and app statistics',
              icon: Icons.bar_chart_outlined,
              gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade700]), // Keep Blue for standard analytics
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const ReportsScreen())),
            ),
            const SizedBox(height: 15),
            MenuCard(
              title: 'Member Management',
              subtitle: 'View and manage all members and their details',
              icon: Icons.group_outlined,
              // Use Deep Teal for the primary management feature
              gradient: LinearGradient(colors: [_primaryColor.withOpacity(0.7), _primaryColor]),
              // MODERN DESIGN CHANGE: Navigate to the full MembersListScreen
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MembersListScreen())),
            ),
          ],
        ),
      ),
    );
  }
}