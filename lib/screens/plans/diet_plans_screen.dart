import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import 'plan_card.dart';
import 'diet_plan_detail_screen.dart';

class DietPlansScreen extends StatefulWidget {
  const DietPlansScreen({super.key});

  @override
  State<DietPlansScreen> createState() => _DietPlansScreenState();
}

class _DietPlansScreenState extends State<DietPlansScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Map<String, dynamic>>> _dietPlansFuture;
  
  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _dietPlansFuture = _firestoreService.getDietPlans();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Select Diet Plan'),
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white, // FIX: White back arrow and title
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _dietPlansFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _accentColor));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error loading plans.', style: TextStyle(color: _accentColor)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No diet plans found.', style: TextStyle(color: Colors.grey.shade600)));
          }

          final plans = snapshot.data!;
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            itemBuilder: (context, index) {
              final plan = plans[index];
              
              return InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => DietPlanDetailScreen(dietPlan: plan)),
                  );
                },
                child: PlanCard(
                  title: plan['title'] ?? 'New Diet Plan',
                  imageUrl: plan['imageUrl'] ?? 'https://via.placeholder.com/150',
                ),
              );
            },
          );
        },
      ),
    );
  }
}