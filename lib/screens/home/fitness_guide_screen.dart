import 'package:flutter/material.dart';
// FontAwesome icons require the package in pubspec.yaml: font_awesome_flutter: ^10.6.0
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'exercise_list_screen.dart';
import 'stretching_screen.dart';
import 'calculators_screen.dart';

class FitnessGuideScreen extends StatelessWidget {
  // FIX: Removed 'const' to ensure correct instantiation in MainScreen
  const FitnessGuideScreen({super.key});
  
  // MODERN DESIGN CHANGE: Color Palette
  static const Color _backgroundColor = Color(0xFFF5F5F5);
  static const Color _primaryColor = Color(0xFF004D40); // Deep Teal

  // MODERN DESIGN CHANGE: Updated categories with start/end colors
  static List<Map<String, dynamic>> categories = [
    { 'name': 'Chest', 'icon': FontAwesomeIcons.shirt, 'color': const Color(0xff2575fc), 'startColor': const Color(0xff4facfe), 'destination': ExerciseListScreen(muscleGroup: 'Chest') },
    { 'name': 'Back', 'icon': FontAwesomeIcons.person, 'color': const Color(0xff8e44ad), 'startColor': const Color(0xff9b59b6), 'destination': ExerciseListScreen(muscleGroup: 'Back') },
    { 'name': 'Shoulders', 'icon': FontAwesomeIcons.dumbbell, 'color': const Color(0xfff4d03f), 'startColor': const Color(0xfff7dc6f), 'destination': ExerciseListScreen(muscleGroup: 'Shoulders') },
    { 'name': 'Legs', 'icon': FontAwesomeIcons.personRunning, 'color': const Color(0xffe67e22), 'startColor': const Color(0xfff39c12), 'destination': ExerciseListScreen(muscleGroup: 'Legs') },
    { 'name': 'Arms', 'icon': FontAwesomeIcons.handBackFist, 'color': const Color(0xff6dd5fa), 'startColor': const Color(0xff2980b9), 'destination': ExerciseListScreen(muscleGroup: 'Arms') },
    { 'name': 'Abs', 'icon': FontAwesomeIcons.fire, 'color': const Color(0xfff5af19), 'startColor': const Color(0xfff12711), 'destination': ExerciseListScreen(muscleGroup: 'Abs') },
    { 'name': 'Stretching', 'icon': FontAwesomeIcons.personWalking, 'color': const Color(0xff96c93d), 'startColor': const Color(0xff00b09b), 'destination': const StretchingScreen() },
    { 'name': 'Calculators', 'icon': FontAwesomeIcons.calculator, 'color': const Color(0xff8E54E9), 'startColor': const Color(0xff4776E6), 'destination': const CalculatorsScreen() },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Fitness Guide'),
        automaticallyImplyLeading: false,
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                'Muscle Groups & Tools',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _primaryColor),
              ),
            ),
            
            // FIX: Smaller, Denser Grid (4 columns)
            GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              // --- CORE FIX: Cross Axis Count is 4 ---
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4, 
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                // FIX: Aspect ratio makes them slightly taller than square for better spacing
                childAspectRatio: 0.85, 
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                
                return _buildCategoryGridCard(
                  title: category['name'],
                  icon: category['icon'],
                  color: category['color'],
                  startColor: category['startColor'],
                  onTap: () {
                    // Navigate to the specific destination stored in the map
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => category['destination']));
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Refined Grid Card (much smaller, icon-centric)
  Widget _buildCategoryGridCard({
    required String title,
    required IconData icon,
    required Color color,
    required Color startColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
        decoration: BoxDecoration(
          // Subtle gradient background
          gradient: LinearGradient(
            colors: [Colors.white, color.withOpacity(0.1)], 
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2), 
              blurRadius: 4, 
              offset: const Offset(0, 2)
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon is prominent, colored by the category color
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color, 
                shape: BoxShape.circle,
              ),
              child: FaIcon(icon, size: 22, color: Colors.white),
            ),
            const SizedBox(height: 8),
            // Title text is small but bold
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}