import 'package:flutter/material.dart';

class FeedbackTile extends StatelessWidget {
  final String username;
  final String sentiment;

  const FeedbackTile({
    super.key,
    required this.username,
    required this.sentiment,
  });

  // MODERN DESIGN CHANGE: New Colors
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral

  // Helper function to determine the color, icon, and background of the MODERN sentiment tag
  Map<String, dynamic> _getSentimentStyle(String sentiment) {
    switch (sentiment.toLowerCase()) {
      case 'positive':
        return {
          'color': Colors.green.shade600,
          'icon': Icons.check_circle_outline,
        };
      case 'negative':
        return {
          'color': _accentColor, // Use Vibrant Coral for negative attention
          'icon': Icons.cancel_outlined,
        };
      case 'natural':
        return {
          'color': Colors.blue.shade600,
          'icon': Icons.chat_bubble_outline,
        };
      default:
        return {
          'color': Colors.grey,
          'icon': Icons.help_outline,
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentimentStyle = _getSentimentStyle(sentiment);
    final Color tagColor = sentimentStyle['color'];
    final IconData icon = sentimentStyle['icon'];

    // MODERN DESIGN CHANGE: Use Card for elevation and rounded edges, margin added to the Card.
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0), // Increased margin for visual separation
      elevation: 4, // Added elevation for a floating, modern look
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)), // More rounded corners
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Username - Bolder and uses Primary Color
            Text(
              username,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _primaryColor, // Highlighted with Deep Teal
              ),
            ),
            // MODERN DESIGN CHANGE: Sentiment Tag with Icon and subtle background
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5.0),
              decoration: BoxDecoration(
                color: tagColor.withOpacity(0.15), // Very light background
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: tagColor, size: 16), // Icon
                  const SizedBox(width: 5),
                  Text(
                    sentiment,
                    style: TextStyle(
                      color: tagColor, // Bold color text
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}