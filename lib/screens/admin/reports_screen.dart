import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../services/firestore_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<Map<String, dynamic>> _analyticsFuture;

  // MODERN DESIGN CHANGE: New Colors
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _analyticsFuture = _firestoreService.getAnalyticsData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Analytics'),
        backgroundColor: _primaryColor, // MODERN DESIGN CHANGE: App Bar color
        foregroundColor: Colors.white,
      ),
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      body: FutureBuilder<Map<String, dynamic>>(
        future: _analyticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF6347)));
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('Could not load analytics data.', style: TextStyle(color: Colors.grey.shade600)));
          }

          final data = snapshot.data!;
          final int newMembers = data['newMembersLast30Days'] ?? 0;
          final int totalFeedback = data['totalFeedback'] ?? 0;
          final int positive = data['positive'] ?? 0;
          final int negative = data['negative'] ?? 0;
          final int natural = data['natural'] ?? 0;
          final Map<String, int> monthlyRegs = data['monthlyRegistrations'] as Map<String, int>? ?? {};

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // MODERN DESIGN CHANGE: Passing accent color to KPI Cards
                    _buildKpiCard('New Members', 'Last 30 Days', newMembers.toString(), Icons.person_add_alt_1, _primaryColor),
                    const SizedBox(width: 16),
                    _buildKpiCard('Total Feedback', 'All Time', totalFeedback.toString(), Icons.feedback, _accentColor),
                  ],
                ),
                const SizedBox(height: 24),
                // MODERN DESIGN CHANGE: Pie Chart colors updated
                _buildChartCard(
                  title: "Feedback Sentiment",
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(value: positive.toDouble(), color: Colors.green.shade500, title: '$positive', radius: 60, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        PieChartSectionData(value: negative.toDouble(), color: _accentColor, title: '$negative', radius: 60, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        PieChartSectionData(value: natural.toDouble(), color: _primaryColor, title: '$natural', radius: 60, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                      sectionsSpace: 4, centerSpaceRadius: 50,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // MODERN DESIGN CHANGE: Bar Chart color updated
                _buildChartCard(
                  title: 'Monthly Registrations',
                  child: BarChart(_buildMonthlyRegChartData(monthlyRegs, _primaryColor)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // MODERN DESIGN CHANGE: Passing color to the chart data builder
  BarChartData _buildMonthlyRegChartData(Map<String, int> monthlyData, Color barColor) {
    final sortedMonths = monthlyData.keys.toList()..sort();
    final List<BarChartGroupData> barGroups = [];
    for (int i = 0; i < sortedMonths.length; i++) {
      final month = sortedMonths[i];
      final count = monthlyData[month]!.toDouble();
      barGroups.add(BarChartGroupData(x: i, barRods: [BarChartRodData(toY: count, color: barColor, width: 16, borderRadius: BorderRadius.circular(4))])); // Use a rounded bar
    }
    return BarChartData(
      barGroups: barGroups,
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index >= 0 && index < sortedMonths.length) {
                final monthStr = sortedMonths[index];
                final date = DateFormat('yyyy-MM').parse(monthStr);
                return Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(DateFormat('MMM').format(date), style: const TextStyle(fontSize: 12)));
              }
              return const Text('');
            },
            reservedSize: 30,
          ),
        ),
      ),
      // MODERN DESIGN CHANGE: Improved grid lines
      gridData: FlGridData(
        show: true,
        drawHorizontalLine: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (value) => const FlLine(color: Color(0xFFE0E0E0), strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
    );
  }

  // MODERN DESIGN CHANGE: Updated KPI Card design (Less boxy, shadow, text color)
  Widget _buildKpiCard(String title, String subtitle, String value, IconData icon, Color color) {
    return Expanded(
      child: Card( // Use Card widget for a nice elevation and shadow
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 12),
              Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)), // Value uses color
              const SizedBox(height: 4),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ],
          ),
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Updated Chart Card design
  Widget _buildChartCard({required String title, required Widget child}) {
    return Card(
      elevation: 4, // Higher elevation
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            SizedBox(height: 250, child: child), // Increased height for better chart viewing
          ],
        ),
      ),
    );
  }
}