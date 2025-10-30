import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart'; // Import for Timestamp

import '../../services/firestore_service.dart';

class AdminMemberProgressScreen extends StatefulWidget {
  final String userId;
  final String username;

  const AdminMemberProgressScreen({
    super.key,
    required this.userId,
    required this.username,
  });

  @override
  State<AdminMemberProgressScreen> createState() => _AdminMemberProgressScreenState();
}

class _AdminMemberProgressScreenState extends State<AdminMemberProgressScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Map<String, dynamic>>> _workoutLogsFuture;

  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _workoutLogsFuture = _firestoreService.getWorkoutLogs(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text("${widget.username}'s Progress"),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _workoutLogsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF6347)));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading progress.', style: TextStyle(color: Colors.grey.shade600)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'This member has not logged any workouts yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: _primaryColor.withOpacity(0.7), fontWeight: FontWeight.w500),
                ),
              ),
            );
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

                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Calories Burned (This Week)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          child: BarChart(_buildWeeklyChart(weeklyData, _accentColor)),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                Text('Workout History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _primaryColor)),
                const SizedBox(height: 10),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: logs.length,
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

  // --- FIXED HELPER METHOD ---
  Map<int, double> _prepareWeeklyChartData(List<Map<String, dynamic>> logs) {
    Map<int, double> weeklyCalories = {1:0, 2:0, 3:0, 4:0, 5:0, 6:0, 7:0};
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final beginningOfWeekDate = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    for (var log in logs) {
      if (log['timestamp'] is Timestamp) { // CHECK IF IT'S A TIMESTAMP
        final timestamp = (log['timestamp'] as Timestamp).toDate(); // SAFELY CAST AND CONVERT
        if (timestamp.isAfter(beginningOfWeekDate) || timestamp.isAtSameMomentAs(beginningOfWeekDate)) {
          final day = timestamp.weekday;
          final calories = double.tryParse(log['calories'] ?? '0') ?? 0.0;
          weeklyCalories[day] = (weeklyCalories[day] ?? 0) + calories;
        }
      }
      // ALSO FIXING THE LOG TILE TIMESTAMP ACCESS
      if (log['timestamp'] is Timestamp) {
        log['timestamp'] = (log['timestamp'] as Timestamp); // Keep it as a Timestamp in the map for _buildLogTile
      }
    }
    return weeklyCalories;
  }

  BarChartData _buildWeeklyChart(Map<int, double> weeklyData, Color barColor) {
    final maxYValue = (weeklyData.values.isEmpty ? 0.0 : weeklyData.values.reduce(max) * 1.2).clamp(100.0, double.infinity);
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
          const style = TextStyle(fontWeight: FontWeight.bold, fontSize: 14);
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
        return BarChartGroupData(x: index, barRods: [BarChartRodData(toY: weeklyData[index + 1] ?? 0, color: barColor, width: 16, borderRadius: BorderRadius.circular(4))]);
      }),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 10),
              Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(fontSize: 14, color: Colors.grey.shade700)),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildLogTile(Map<String, dynamic> log) {
    // FIXING TIMESTAMP ACCESS HERE TOO
    final timestampObject = log['timestamp'];
    final DateTime? timestamp = timestampObject is Timestamp ? timestampObject.toDate() : null;
    final String formattedDate = timestamp != null ? DateFormat('MMMM d, yyyy').format(timestamp) : 'No Date';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formattedDate, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${log['calories'] ?? '0'} kcal', style: TextStyle(fontWeight: FontWeight.w800, color: _accentColor, fontSize: 14)),
                )
              ],
            ),
            const Divider(height: 20),
            _buildStatDetail('Treadmill Distance:', '${log['treadmillDist'] ?? '0'} m'),
            _buildStatDetail('Treadmill Time:', '${log['treadmillTime'] ?? '0'} min'),
            _buildStatDetail('Weights Lifted:', '${log['weightsKGs'] ?? '0'} KGs'),
            _buildStatDetail('Weights Time:', '${log['weightsTime'] ?? '0'} min'),
          ],
        ),
      ),
    );
  }
  
  Widget _buildStatDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}