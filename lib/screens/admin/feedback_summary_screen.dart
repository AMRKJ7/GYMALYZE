import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';

class FeedbackSummaryScreen extends StatefulWidget {
  const FeedbackSummaryScreen({super.key});

  @override
  State<FeedbackSummaryScreen> createState() => _FeedbackSummaryScreenState();
}

class _FeedbackSummaryScreenState extends State<FeedbackSummaryScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);
  final Color _neutralColor = Colors.lightBlue.shade600; // Active Blue for Neutral

  void _showReplyDialog(String userId, String originalFeedback) {
    final replyController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text('Reply to Feedback', style: TextStyle(color: _primaryColor, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Original: "$originalFeedback"', maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            TextField(
              controller: replyController,
              decoration: InputDecoration(
                hintText: 'Enter your reply...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: _accentColor, width: 2)),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              final replyText = replyController.text.trim();
              if (replyText.isNotEmpty) {
                _firestoreService.sendNotification(userId, 'A Reply to Your Feedback', replyText);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reply sent!', style: const TextStyle(color: Colors.white)), backgroundColor: _primaryColor));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _accentColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback Summary'),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
      ),
      backgroundColor: _backgroundColor,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('feedback').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _accentColor));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No feedback submitted yet.', style: TextStyle(color: Colors.grey.shade600)));
          }

          final feedbackDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: feedbackDocs.length,
            itemBuilder: (context, index) {
              final data = feedbackDocs[index].data() as Map<String, dynamic>;
              
              // FIX 1: Ensure username display. Defaulting to 'Member' if null.
              final String username = data['username'] ?? 'Member'; 
              
              final String sentiment = data['sentiment'] ?? 'Unknown';
              final String feedbackText = data['text'] ?? '';
              final String userId = data['userId'] ?? '';
              final String trainerName = data['trainerName'] ?? 'N/A';
              final Timestamp? timestamp = data['timestamp'];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 6, // More active elevation
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // More rounded
                child: Padding(
                  padding: const EdgeInsets.all(20.0), // Increased padding
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Username and Sentiment Tag Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            username, 
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: _primaryColor) // Bolder, darker name
                          ),
                          _buildSentimentTag(sentiment),
                        ],
                      ),
                      
                      // Trainer Name and Timestamp Row
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Trainer: $trainerName', 
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontStyle: FontStyle.italic)
                            ),
                            if (timestamp != null)
                              Text(DateFormat('MMM d, h:mm a').format(timestamp.toDate()), style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                        
                      const Divider(height: 25),
                      
                      // Feedback Text
                      Text(feedbackText, style: const TextStyle(color: Colors.black87, fontSize: 15, height: 1.5)),
                      const SizedBox(height: 15),
                      
                      // Reply Button
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          icon: Icon(Icons.reply_all_outlined, size: 18, color: _accentColor),
                          label: Text('Reply', style: TextStyle(color: _accentColor, fontWeight: FontWeight.bold)),
                          onPressed: () => _showReplyDialog(userId, feedbackText),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // --- HELPER WIDGET (Fixed Sentiment Word and Active Colors) ---
  Widget _buildSentimentTag(String sentiment) {
    Color tagColor;
    String displaySentiment;
    IconData icon;

    switch (sentiment.toLowerCase()) {
      case 'positive':
        tagColor = Colors.green.shade600;
        displaySentiment = 'POSITIVE';
        icon = Icons.check_circle_outline;
        break;
      case 'negative':
        tagColor = _accentColor; // Vibrant Coral for NEGATIVE
        displaySentiment = 'NEGATIVE';
        icon = Icons.cancel_outlined;
        break;
      case 'natural':
        // FIX 2: Change 'natural' database value to display 'NEUTRAL'
        tagColor = _neutralColor; 
        displaySentiment = 'NEUTRAL';
        icon = Icons.sentiment_neutral;
        break;
      default:
        tagColor = Colors.grey;
        displaySentiment = 'UNKNOWN';
        icon = Icons.help_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tagColor.withOpacity(0.2), // Increased opacity for an "active" look
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tagColor.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: tagColor, size: 16),
          const SizedBox(width: 5),
          Text(
            displaySentiment, // Use the corrected display name
            style: TextStyle(
              color: tagColor,
              fontWeight: FontWeight.w900, // Extra bold
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}