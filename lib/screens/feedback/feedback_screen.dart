import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firestore_service.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController _feedbackController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;
  
  // Trainer List and Selected Trainer State
  String? _selectedTrainer;
  final List<String> _trainerNames = [
    'Sarah Chen', 'Markus Bell', 'Jessica Lee', 'Alex Johnson', 
    'Omar Khalil', 'Emily Rose', 'David Chung'
  ];

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); 
  final Color _accentColor = const Color(0xFFFF6347); 
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    final text = _feedbackController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (text.isEmpty || _selectedTrainer == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a trainer and enter your feedback.')));
      }
      return;
    }
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('You must be logged in to submit feedback.')));
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      // FIX: Passing the selected trainer name to the service
      await _firestoreService.addFeedback(
        userId: user.uid,
        username: user.displayName ?? 'Anonymous User',
        feedbackText: text,
        trainerName: _selectedTrainer, // PASS TRAINER NAME
      );

      if (mounted) {
        _feedbackController.clear();
        setState(() => _selectedTrainer = null); // Reset form
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Thank you! Your feedback has been submitted for AI analysis.'),
            backgroundColor: _primaryColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit feedback: $e'),
            backgroundColor: _accentColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Give Session Feedback'),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'How Was Your Session?',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _primaryColor),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your comments will be processed instantly by our AI sentiment analyzer to improve gym services.',
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 30),
            
            // NEW: Trainer Selection Dropdown
            _buildTrainerDropdown(),
            const SizedBox(height: 20),

            // TEXT INPUT FIELD
            TextFormField(
              controller: _feedbackController,
              maxLines: 8,
              maxLength: 500,
              keyboardType: TextInputType.multiline,
              style: const TextStyle(color: Colors.black87),
              decoration: InputDecoration(
                hintText: 'Share your thoughts on the workout, facilities, or trainers...',
                hintStyle: TextStyle(color: Colors.grey.shade500),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _accentColor, width: 2.0)),
              ),
            ),
            const SizedBox(height: 40.0),

            // SUBMIT BUTTON
            ElevatedButton(
              onPressed: _isLoading ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor, 
                disabledBackgroundColor: _accentColor.withOpacity(0.5),
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                elevation: 5,
                shadowColor: _accentColor.withOpacity(0.4),
              ),
              child: _isLoading
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                  : const Text('Submit Feedback for Analysis', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainerDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedTrainer,
      hint: const Text('Select Trainer *', style: TextStyle(color: Colors.black87)),
      decoration: InputDecoration(
        labelText: 'Trainer Name',
        prefixIcon: Icon(Icons.person_search, color: _primaryColor.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _accentColor, width: 2.0)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: _trainerNames.map((String trainer) {
        return DropdownMenuItem<String>(
          value: trainer,
          child: Text(trainer),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedTrainer = newValue;
        });
      },
    );
  }
}