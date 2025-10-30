import 'package:flutter/material.dart';
import 'notification_tile.dart'; // Import our new reusable widget

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    // Dummy data for example
    const int unreadCount = 2; 

    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // MODERN DESIGN CHANGE: Unread Count and Today Filter
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'You have $unreadCount new notifications',
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold, 
                  color: _primaryColor, // Deep Teal
                ),
              ),
              // Time Filter Button (Less obtrusive, using chip style)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _accentColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Today', 
                  style: TextStyle(
                    color: _accentColor, 
                    fontWeight: FontWeight.bold
                  )
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Create the notification tiles using our custom widget
          NotificationTile(
            icon: Icons.fitness_center,
            iconBackgroundColor: _primaryColor, // Deep Teal
            title: 'Workout Reminder',
            subtitle: "Don't forget today's Full Body Workout! Tap to view your plan.",
            isNew: true, // Mark as new
          ),
          NotificationTile(
            icon: Icons.restaurant_menu,
            iconBackgroundColor: Colors.green.shade600,
            title: 'Diet & Nutrition',
            subtitle: 'Your healthy meal plan for today is ready. Check now!',
            isNew: true, // Mark as new
          ),
          NotificationTile(
            icon: Icons.star_border,
            iconBackgroundColor: Colors.blue.shade600,
            title: 'Progress Milestones',
            subtitle: "You've completed 5 workout sessions this week - great job!",
            isNew: false,
          ),
          NotificationTile(
            icon: Icons.chat_bubble_outline,
            iconBackgroundColor: _accentColor, // Vibrant Coral
            title: 'Feedback / Motivation',
            subtitle: "Share how you feel after today's session to help us improve your plan.",
            isNew: false,
          ),
          // Example of an old notification
          NotificationTile(
            icon: Icons.history,
            iconBackgroundColor: Colors.grey.shade500,
            title: 'System Update',
            subtitle: "A new version with improved stability is available. Update now!",
            isNew: false,
          ),
        ],
      ),
    );
  }
}