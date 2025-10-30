import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; 
import 'sentiment_service.dart'; // Assume this path is correct

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final SentimentService _sentimentService = SentimentService(); // Assume SentimentService is available

  // =========================================================================
  // MEMBER DATA FETCHES (PLANS & GUIDES)
  // =========================================================================

  Future<List<Map<String, dynamic>>> getWorkoutPlans() async {
    try {
      QuerySnapshot querySnapshot = await _db.collection('workoutPlans').get();
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print("Error fetching workout plans: $e");
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getDietPlans() async {
    try {
      QuerySnapshot querySnapshot = await _db.collection('dietPlans').get();
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print("Error fetching diet plans: $e");
      return [];
    }
  }
  
  /// Fetches exercises for a specific muscle group, enforcing uppercase for case-insensitive querying.
  Future<List<Map<String, dynamic>>> getExercisesByMuscleGroup(String muscleGroup) async {
    try {
      // FIX: Standardize the casing (assuming ALL CAPS in the database) to ensure the query works.
      final String standardizedMuscleGroup = muscleGroup.toUpperCase();

      QuerySnapshot querySnapshot = await _db.collection('exercises')
          .where('muscleGroup', isEqualTo: standardizedMuscleGroup) 
          .get();
          
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print("Error fetching exercises: $e");
      return [];
    }
  }
  
  Future<List<Map<String, dynamic>>> getStretches() async {
    try {
      QuerySnapshot querySnapshot = await _db.collection('stretches').get();
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print("Error fetching stretches: $e");
      return [];
    }
  }

  // =========================================================================
  // PROGRESS & PROFILE MANAGEMENT
  // =========================================================================
  
  Future<void> logWorkout(String userId, Map<String, dynamic> workoutData) async {
    try {
      await _db.collection('users').doc(userId).collection('progress').add({
        ...workoutData, 
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error logging workout: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getWorkoutLogs(String userId) async {
    try {
      QuerySnapshot querySnapshot = await _db.collection('users').doc(userId).collection('progress').orderBy('timestamp', descending: true).get();
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error getting workout logs: $e');
      return [];
    }
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await _db.collection('users').doc(userId).update(data);
    } catch (e) {
      print("Error updating user profile: $e");
    }
  }

  // =========================================================================
  // FEEDBACK & NOTIFICATION (FR7)
  // =========================================================================

  /// Saves user feedback for sentiment analysis.
  Future<void> addFeedback({
    required String feedbackText,
    required String userId,
    String? username,
    String? trainerName, // ADDED: Trainer Name for admin tracking
  }) async {
    try {
      String sentimentResult = _sentimentService.analyzeSentiment(feedbackText);
      
      await _db.collection('feedback').add({
        'text': feedbackText, 
        'userId': userId, 
        'username': username,
        'trainerName': trainerName, // Saved to Firestore
        'timestamp': FieldValue.serverTimestamp(),
        'sentiment': sentimentResult,
        'status': 'New', 
      });
    } catch (e) {
      print("Error adding feedback: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getFeedbackForUser(String userId) async {
    try {
      QuerySnapshot querySnapshot = await _db
          .collection('feedback')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();
          
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print("Error fetching user feedback: $e");
      return [];
    }
  }
  
  Future<void> sendNotification(String userId, String title, String message) async {
    try {
      await _db.collection('notifications').add({
        'userId': userId, 
        'title': title, 
        'message': message,
        'timestamp': FieldValue.serverTimestamp(), 
        'isRead': false,
      });
    } catch (e) {
      print("Error sending notification: $e");
    }
  }

  // =========================================================================
  // ADMIN & ANALYTICS
  // =========================================================================

  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      QuerySnapshot querySnapshot = await _db.collection('users').orderBy('createdOn', descending: true).get();
      return querySnapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print("Error getting all users: $e");
      return [];
    }
  }

  /// Retrieves analytics data including member counts and feedback sentiment.
  Future<Map<String, dynamic>> getAnalyticsData() async {
    try {
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));

      QuerySnapshot userSnapshot = await _db.collection('users').get();
      int totalMembers = userSnapshot.docs.length;
      
      // Calculate new members in the last 30 days
      int newMembersLast30Days = userSnapshot.docs.where((doc) {
        // FIX: Ensure safe access to data map before checking key/casting
        final userData = doc.data() as Map<String, dynamic>; 
        if (userData.containsKey('createdOn')) {
          final timestamp = userData['createdOn'] as Timestamp?;
          return timestamp != null && timestamp.toDate().isAfter(thirtyDaysAgo);
        }
        return false;
      }).length;
      
      // Aggregate monthly registrations
      Map<String, int> monthlyRegistrations = {};
      for (var doc in userSnapshot.docs) {
         final userData = doc.data() as Map<String, dynamic>;
        if (userData.containsKey('createdOn')) {
          final timestamp = userData['createdOn'] as Timestamp?;
          if (timestamp != null) {
            final month = DateFormat('yyyy-MM').format(timestamp.toDate());
            monthlyRegistrations[month] = (monthlyRegistrations[month] ?? 0) + 1;
          }
        }
      }

      // Calculate feedback sentiment counts
      QuerySnapshot feedbackSnapshot = await _db.collection('feedback').get();
      int totalFeedback = feedbackSnapshot.docs.length;
      int positiveCount = 0;
      int negativeCount = 0;
      int naturalCount = 0;
      for (var doc in feedbackSnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        final sentiment = data?['sentiment']?.toString().toLowerCase();
        if (sentiment == 'positive') positiveCount++;
        else if (sentiment == 'negative') negativeCount++;
        else if (sentiment == 'natural') naturalCount++;
      }

      return {
        'totalMembers': totalMembers, 'newMembersLast30Days': newMembersLast30Days,
        'totalFeedback': totalFeedback, 'positive': positiveCount,
        'negative': negativeCount, 'natural': naturalCount,
        'monthlyRegistrations': monthlyRegistrations,
      };
    } catch (e) {
      print('Error getting analytics data: $e');
      return {};
    }
  }
}