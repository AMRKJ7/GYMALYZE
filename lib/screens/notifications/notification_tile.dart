import 'package:flutter/material.dart';

class NotificationTile extends StatelessWidget {
  final IconData icon;
  final Color iconBackgroundColor;
  final String title;
  final String subtitle;
  final bool isNew; // Added property to indicate unread status

  const NotificationTile({
    super.key,
    required this.icon,
    required this.iconBackgroundColor,
    required this.title,
    required this.subtitle,
    this.isNew = false, // Default to false
  });

  @override
  Widget build(BuildContext context) {
    // MODERN DESIGN CHANGE: Use Card for elevation and clip behavior
    return Card(
      elevation: 4, // Increased elevation for floating look
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The colored circle with the icon
            Container(
              padding: const EdgeInsets.all(10.0), // Slightly larger padding
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 24), // Larger icon
            ),
            const SizedBox(width: 16.0),
            // The text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: Colors.black87),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14, height: 1.3),
                  ),
                ],
              ),
            ),
            // MODERN DESIGN CHANGE: Trailing indicator and delete action
            if (isNew) 
              Container(
                margin: const EdgeInsets.only(left: 10),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.red.shade400, // Attention color for new messages
                  shape: BoxShape.circle,
                ),
              ),
            // The delete icon
            IconButton(
              icon: Icon(Icons.close, color: Colors.grey.shade400, size: 20),
              onPressed: () {
                // TODO: Implement delete functionality
              },
            ),
          ],
        ),
      ),
    );
  }
}