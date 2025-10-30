import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart'; // Needed for Timestamp conversion

import '../../services/firestore_service.dart';
import 'log_workout_screen.dart';

class TrackProgressScreen extends StatefulWidget {
  const TrackProgressScreen({super.key});
  @override
  State<TrackProgressScreen> createState() => _TrackProgressScreenState();
}

class _TrackProgressScreenState extends State<TrackProgressScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final String? _userId = FirebaseAuth.instance.currentUser?.uid;
  late Future<List<Map<String, dynamic>>> _workoutLogsFuture;

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _loadWorkoutLogs();
  }

  void _loadWorkoutLogs() {
    final String? currentUserId = _userId;
    if (currentUserId != null) {
      setState(() {
        _workoutLogsFuture = _firestoreService.getWorkoutLogs(currentUserId);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) return const Scaffold(body: Center(child: Text("Error: No user logged in.")));

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Your Progress'), 
        automaticallyImplyLeading: false,
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).push(MaterialPageRoute(builder: (context) => const LogWorkoutScreen()));
          _loadWorkoutLogs();
        },
        backgroundColor: _accentColor, // Vibrant Coral FAB
        child: const Icon(Icons.add, color: Colors.white, size: 30),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _workoutLogsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: _accentColor));
          if (snapshot.hasError) return Center(child: Text('Error loading progress.', style: TextStyle(color: _accentColor)));
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Padding(padding: EdgeInsets.all(30.0), child: Text('Log your first workout using the "+" button!', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.grey))));
          }

          final logs = snapshot.data!;
          final int totalWorkouts = logs.length;
          final double totalCalories = logs.fold(0.0, (sum, log) => sum + (double.tryParse(log['calories'] ?? '0') ?? 0.0));
          final weeklyData = _prepareWeeklyChartData(logs);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildStatCard('Total Workouts', totalWorkouts.toString(), Icons.fitness_center, _primaryColor),
                    const SizedBox(width: 16),
                    _buildStatCard('Total Calories', totalCalories.toStringAsFixed(0), Icons.local_fire_department, _accentColor),
                  ],
                ),
                const SizedBox(height: 24),
                
                Text('Weekly Calorie Burn', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
                const SizedBox(height: 16),
                
                // Chart Container
                Container(
                  height: 220,
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  decoration: BoxDecoration(
                    color: Colors.white, 
                    borderRadius: BorderRadius.circular(15), 
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                  ),
                  child: BarChart(_buildWeeklyChart(weeklyData)),
                ),
                
                const SizedBox(height: 24),
                
                Text('Recent Workout History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
                const SizedBox(height: 10),
                
                // Recent Logs List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logs.length > 5 ? 5 : logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return _buildLogTile(log);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- HELPER WIDGETS AND LOGIC ---
  Map<int, double> _prepareWeeklyChartData(List<Map<String, dynamic>> logs) {
    Map<int, double> weeklyCalories = {1:0, 2:0, 3:0, 4:0, 5:0, 6:0, 7:0};
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final beginningOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    for (var log in logs) {
      if (log['timestamp'] is Timestamp) { // FIXED: Safe casting for Timestamp
        final timestamp = (log['timestamp'] as Timestamp).toDate();
        if (timestamp.isAfter(beginningOfWeekDate) || timestamp.isAtSameMomentAs(beginningOfWeekDate)) {
            final day = timestamp.weekday;
            final calories = double.tryParse(log['calories'] ?? '0') ?? 0.0;
            weeklyCalories[day] = (weeklyCalories[day] ?? 0) + calories;
        }
      }
    }
    return weeklyCalories;
  }

  BarChartData _buildWeeklyChart(Map<int, double> weeklyData) {
    final maxYValue = (weeklyData.values.isEmpty ? 0.0 : weeklyData.values.reduce(math.max) * 1.2).clamp(100.0, double.infinity);
    return BarChartData(
      alignment: BarChartAlignment.spaceAround,
      maxY: maxYValue,
      barTouchData: BarTouchData(enabled: true),
      titlesData: FlTitlesData(
        show: true,
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 38, getTitlesWidget: (value, meta) {
          const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey);
          String text;
          switch (value.toInt()) {
            case 0: text = 'M'; break; case 1: text = 'T'; break; case 2: text = 'W'; break;
            case 3: text = 'T'; break; case 4: text = 'F'; break; case 5: text = 'S'; break;
            case 6: text = 'S'; break; default: text = ''; break;
          }
          return Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(text, style: style));
        })),
      ),
      borderData: FlBorderData(show: false),
      gridData: const FlGridData(show: false),
      barGroups: List.generate(7, (index) {
        // MODERN DESIGN: Use Vibrant Coral for chart bars
        return BarChartGroupData(x: index, barRods: [
            BarChartRodData(toY: weeklyData[index + 1] ?? 0, color: _accentColor, width: 18, borderRadius: BorderRadius.circular(5))
        ]);
      }),
    );
  }

  // MODERN DESIGN: Stat Card (reused from Admin screens)
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 12),
              Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
            ],
          ),
        ),
      ),
    );
  }
  
  // MODERN DESIGN: Log Tile
  Widget _buildLogTile(Map<String, dynamic> log) {
    final timestamp = log['timestamp'] is Timestamp ? (log['timestamp'] as Timestamp).toDate() : null;
    final String formattedDate = timestamp != null ? DateFormat('EEEE, MMMM d, yyyy').format(timestamp) : 'No Date';
    
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formattedDate, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _primaryColor)),
                // Highlight calories
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${log['calories'] ?? '0'} kcal', style: TextStyle(fontWeight: FontWeight.bold, color: _accentColor)),
                ),
              ],
            ),
            const Divider(height: 20),
            _buildLogRow(Icons.directions_run_outlined, 'Treadmill Distance', '${log['treadmillDist'] ?? '0'} meters'),
            _buildLogRow(Icons.timer_outlined, 'Treadmill Time', '${log['treadmillTime'] ?? '0'} min'),
            _buildLogRow(Icons.monitor_weight_outlined, 'Weights KGs', '${log['weightsKGs'] ?? '0'} KGs'),
            _buildLogRow(Icons.timer, 'Weights Time', '${log['weightsTime'] ?? '0'} min'),
          ],
        ),
      ),
    );
  }

  Widget _buildLogRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Icon(icon, color: _primaryColor.withOpacity(0.7), size: 20),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 15, color: Colors.black87)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black)),
        ],
      ),
    );
  }
}