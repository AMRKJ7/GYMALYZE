import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/firestore_service.dart';

class LogWorkoutScreen extends StatefulWidget {
  const LogWorkoutScreen({super.key});

  @override
  State<LogWorkoutScreen> createState() => _LogWorkoutScreenState();
}

class _LogWorkoutScreenState extends State<LogWorkoutScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  
  final TextEditingController _treadmillDistController = TextEditingController();
  final TextEditingController _treadmillTimeController = TextEditingController();
  final TextEditingController _weightsKGsController = TextEditingController();
  final TextEditingController _weightsTimeController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void dispose() {
    _treadmillDistController.dispose();
    _treadmillTimeController.dispose();
    _weightsKGsController.dispose();
    _weightsTimeController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _saveWorkout() {
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error: User not logged in.')));
      return;  
    }
    
    final Map<String, dynamic> workoutData = {
      'treadmillDist': _treadmillDistController.text,
      'treadmillTime': _treadmillTimeController.text,
      'weightsKGs': _weightsKGsController.text,
      'weightsTime': _weightsTimeController.text,
      'calories': _caloriesController.text,
    };

    _firestoreService.logWorkout(user.uid, workoutData);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Workout saved!'), backgroundColor: _primaryColor),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text("Log Today's Workout"),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // MODERN DESIGN CHANGE: Section Header
            Text('Treadmill', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
            const Divider(color: Colors.grey, height: 25),
            _buildTextField(controller: _treadmillDistController, label: 'Distance (meters)', icon: Icons.straighten),
            const SizedBox(height: 16),
            _buildTextField(controller: _treadmillTimeController, label: 'Time (minutes)', icon: Icons.access_time),
            const SizedBox(height: 30),
            
            // MODERN DESIGN CHANGE: Section Header
            Text('Weights', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
            const Divider(color: Colors.grey, height: 25),
            _buildTextField(controller: _weightsKGsController, label: 'Weight (KGs)', icon: Icons.monitor_weight),
            const SizedBox(height: 16),
            _buildTextField(controller: _weightsTimeController, label: 'Time (minutes)', icon: Icons.access_time),
            const SizedBox(height: 30),
            
            // MODERN DESIGN CHANGE: Section Header
            Text('Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
            const Divider(color: Colors.grey, height: 25),
            // Highlight the most important field (Calories) with the accent color
            _buildTextField(controller: _caloriesController, label: 'Total Calories Burned', icon: Icons.local_fire_department, isAccent: true),
            const SizedBox(height: 40),
            
            // The main "Save Workout" button
            ElevatedButton(
              onPressed: _saveWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor,
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                elevation: 5,
              ),
              child: const Text('Save Workout', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Reusable TextField helper
  Widget _buildTextField({
    required TextEditingController controller, 
    required String label, 
    required IconData icon,
    bool isAccent = false,
  }) {
    final Color focusColor = isAccent ? _accentColor : _primaryColor;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: _primaryColor.withOpacity(0.7)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: focusColor, width: 2.0)),
        ),
      ),
    );
  }
}