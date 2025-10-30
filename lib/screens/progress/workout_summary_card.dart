import 'package:flutter/material.dart';

class WorkoutSummaryCard extends StatelessWidget {
  final String title;
  final String treadmillDist;
  final String treadmillTime;
  final String weightsKGs;
  final String weightsTime;
  final String subtitle;
  final String calories;
  final Color cardColor; // This property will now be ignored/overridden for the modern look
  final Color iconColor; // This property will be used for the primary Deep Teal icons

  // MODERN DESIGN CHANGE: Color Palette (internal defaults)
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral

  const WorkoutSummaryCard({
    super.key,
    required this.title,
    required this.treadmillDist,
    required this.treadmillTime,
    required this.weightsKGs,
    required this.weightsTime,
    required this.subtitle,
    required this.calories,
    // The following are still required but will be integrated into the new design structure
    required this.cardColor, 
    this.iconColor = Colors.black87, // Default icon color (now ignored in favor of _primaryColor)
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      // MODERN DESIGN CHANGE: Always use white background and high elevation
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
      elevation: 6,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Section
            Text(
              title, 
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)
            ),
            const SizedBox(height: 16),
            
            // Stats Section
            _buildStatRow(Icons.directions_run_outlined, 'Treadmill Distance', treadmillDist, 'Time', treadmillTime),
            const Divider(height: 25, color: Color(0xFFE0E0E0)),
            _buildStatRow(Icons.fitness_center_outlined, 'Weights Lifted', weightsKGs, 'Time', weightsTime),
            
            const SizedBox(height: 20),
            
            // MODERN DESIGN CHANGE: Calories Highlight Box
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _accentColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subtitle, 
                    style: TextStyle(fontSize: 16, color: _accentColor, fontWeight: FontWeight.w600)
                  ),
                  Text(
                    '$calories Cals', 
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _accentColor)
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Simplified Stat Row
  Widget _buildStatRow(IconData icon, String label, String value1, String label2, String value2) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and Label
          Icon(icon, color: _primaryColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label, 
                  style: TextStyle(fontSize: 15, color: _primaryColor, fontWeight: FontWeight.bold)
                ),
                Text(
                  value1, 
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade700)
                ),
              ],
            ),
          ),
          
          // Secondary Stat (Time)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                label2, 
                style: const TextStyle(fontSize: 15, color: Colors.black, fontWeight: FontWeight.bold)
              ),
              Text(
                value2, 
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700)
              ),
            ],
          ),
        ],
      ),
    );
  }
}