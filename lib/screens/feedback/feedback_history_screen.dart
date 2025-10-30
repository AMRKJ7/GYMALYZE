import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
// NOTE: You must also import cloud_firestore for the Timestamp toDate() fix 
// if your FirestoreService returns a data map with a Timestamp object.
import 'package:cloud_firestore/cloud_firestore.dart'; 
import '../../services/firestore_service.dart';

class FeedbackHistoryScreen extends StatefulWidget {
  const FeedbackHistoryScreen({super.key});

  @override
  State<FeedbackHistoryScreen> createState() => _FeedbackHistoryScreenState();
}

class _FeedbackHistoryScreenState extends State<FeedbackHistoryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Map<String, dynamic>>> _feedbackFuture;

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    // Load the feedback history for the current user when the screen starts
    final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId != null) {
      _feedbackFuture = _firestoreService.getFeedbackForUser(currentUserId);
    } else {
      // Handle the case where there is no user logged in
      _feedbackFuture = Future.error('User not logged in.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      appBar: AppBar(
        title: const Text('My Feedback History'),
        backgroundColor: _primaryColor, // MODERN DESIGN CHANGE: Primary Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _feedbackFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _accentColor));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading history.', style: TextStyle(color: _accentColor)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'You have not submitted any feedback yet. We welcome your input!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: _primaryColor.withOpacity(0.7), fontWeight: FontWeight.w500),
                ),
              ),
            );
          }

          final feedbackList = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: feedbackList.length,
            itemBuilder: (context, index) {
              final feedback = feedbackList[index];
              return _buildFeedbackTile(feedback);
            },
          );
        },
      ),
    );
  }

  // Helper widget to build each modern feedback item card
  Widget _buildFeedbackTile(Map<String, dynamic> feedback) {
    final String text = feedback['text'] ?? 'No content';
    final String sentiment = feedback['sentiment'] ?? 'Pending';
    
    // Safety check and conversion for Timestamp
    final timestampObject = feedback['timestamp'];
    final DateTime? timestamp = timestampObject is Timestamp ? timestampObject.toDate() : null;
    final String formattedDate = timestamp != null
        ? DateFormat('MMM d, yyyy h:mm a').format(timestamp) // Added time format
        : 'No Date';

    return Card(
      elevation: 4, // Increased elevation
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formattedDate, 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _primaryColor)
                ),
                _buildSentimentTag(sentiment),
              ],
            ),
            const Divider(height: 24),
            Text(
              text,
              style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  // Enhanced helper to build the colored sentiment tag with an icon
  Widget _buildSentimentTag(String sentiment) {
    Color tagColor;
    IconData icon;
    switch (sentiment.toLowerCase()) {
      case 'positive':
        tagColor = Colors.green.shade600;
        icon = Icons.check_circle_outline;
        break;
      case 'negative':
        tagColor = _accentColor; // Use Vibrant Coral
        icon = Icons.cancel_outlined;
        break;
      case 'natural':
        tagColor = Colors.blue.shade600;
        icon = Icons.chat_bubble_outline;
        break;
      default:
        tagColor = Colors.grey;
        icon = Icons.help_outline;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: tagColor, size: 16),
          const SizedBox(width: 6),
          Text(
            sentiment,
            style: TextStyle(color: tagColor, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }
}