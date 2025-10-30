import 'package:flutter/material.dart';

class DietPlanDetailScreen extends StatefulWidget {
  final Map<String, dynamic> dietPlan;
  const DietPlanDetailScreen({super.key, required this.dietPlan});

  @override
  State<DietPlanDetailScreen> createState() => _DietPlanDetailScreenState();
}

class _DietPlanDetailScreenState extends State<DietPlanDetailScreen> {
  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);
  final Color _successColor = Colors.green.shade600;

  // State for user input
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  
  // State for results
  double _calculatedBMR = 0.0;
  List<bool> _mealCompleted = [];
  
  // State for Scaled Macros (will be updated after calculation button press)
  int _targetCalories = 0;
  String _scaledProtein = '';
  String _scaledCarbs = '';
  String _scaledFats = '';

  @override
  void initState() {
    super.initState();
    // Initialize completion status
    final List<dynamic> meals = widget.dietPlan['dailyPlan']?['meals'] ?? [];
    _mealCompleted = List<bool>.filled(meals.length, false);
    
    // Initialize macro states with base plan values
    final dailyPlan = widget.dietPlan['dailyPlan'] ?? {};
    _targetCalories = dailyPlan['totalCalories'] ?? 0;
    _scaledProtein = dailyPlan['protein'] ?? '0g';
    _scaledCarbs = dailyPlan['carbs'] ?? '0g';
    _scaledFats = dailyPlan['fats'] ?? '0g';
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  // --- CORE CALCULATION AND SCALING LOGIC ---
  void _recalculateAndScalePlan() {
    final double w = double.tryParse(_weightController.text) ?? 0;
    final double h = double.tryParse(_heightController.text) ?? 0;
    final Map<String, dynamic> basePlan = widget.dietPlan['dailyPlan'] ?? {};
    
    if (w <= 0 || h <= 0) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid height and weight.')));
      return;
    }

    // 1. Calculate BMR (Required Calorie Target)
    double baseBmr = 66 + (13.7 * w) + (5 * h) - (6.8 * 30); // Placeholder age 30
    double newBMR = baseBmr * 1.375;
    int newTargetCalories = newBMR.round();
    
    // 2. Extract Base Macro Values from Fixed Strings (assuming grams 'g' or 'KGs' unit)
    final double basePlanCals = (basePlan['totalCalories'] as int?)?.toDouble() ?? 1.0;
    final double baseProteinGrams = double.tryParse((basePlan['protein'] ?? '0g').replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final double baseCarbsGrams = double.tryParse((basePlan['carbs'] ?? '0g').replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    final double baseFatsGrams = double.tryParse((basePlan['fats'] ?? '0g').replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    
    // Safety check for base calories to prevent division by zero
    if (basePlanCals == 0.0) {
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan data error: Base calories are zero.')));
        return;
    }

    // 3. Define Scaling Factor
    final double scalingFactor = newTargetCalories / basePlanCals;

    // 4. Apply Scaling Factor to Macros
    final int scaledProtein = (baseProteinGrams * scalingFactor).round();
    final int scaledCarbs = (baseCarbsGrams * scalingFactor).round();
    final int scaledFats = (baseFatsGrams * scalingFactor).round();

    setState(() {
      _calculatedBMR = newBMR;
      _targetCalories = newTargetCalories;
      _scaledProtein = '${scaledProtein}g';
      _scaledCarbs = '${scaledCarbs}g';
      _scaledFats = '${scaledFats}g';
    });
    
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan scaled to ${_targetCalories} kcal!')));
  }

  // --- MEAL COMPLETION LOGIC (Unchanged) ---
  void _toggleMealCompletion(int index) {
    setState(() {
      _mealCompleted[index] = !_mealCompleted[index];
      
      if (!_mealCompleted.contains(false)) {
        Future.delayed(const Duration(milliseconds: 500), () { 
          if(mounted) _showCompletionDialog();
        });
      }
    });
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Plan Crushed! 🥑", style: TextStyle(color: _successColor, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.thumb_up_alt, color: _successColor, size: 60),
            const SizedBox(height: 16),
            const Text("You successfully tracked all your meals for the day. Consistency is key!", textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text("Awesome!", style: TextStyle(color: _accentColor, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Extract data
    final String planName = widget.dietPlan['title'] ?? 'Diet Plan';
    final String imageUrl = widget.dietPlan['imageUrl'] ?? '';
    final List<dynamic> meals = widget.dietPlan['dailyPlan']?['meals'] ?? [];
    
    // --- Determine if the plan matches calculated needs (using the SCALED target) ---
    final bool isCalorieMatch = _calculatedBMR > 0 && 
                                _targetCalories >= (_calculatedBMR.round() - 200) && 
                                _targetCalories <= (_calculatedBMR.round() + 200);

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            stretch: true,
            backgroundColor: _primaryColor, 
            foregroundColor: Colors.white, 
            flexibleSpace: FlexibleSpaceBar(
title: Text(
  planName,
  style: const TextStyle(
    color: Colors.white, // White text color
    fontWeight: FontWeight.bold,
    shadows: [
      Shadow(
        blurRadius: 10,
        color: Colors.white, // Soft white glow
        offset: Offset(0, 0),
      ),
    ],
  ),
),
              background: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade400, child: const Center(child: Icon(Icons.image_not_supported, size: 50, color: Colors.white))),
              ),
              stretchModes: const [StretchMode.zoomBackground],
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              // --- 1. USER INPUT AND CALCULATION CARD (PULLED UP) ---
              Container(
                transform: Matrix4.translationValues(0.0, -20.0, 0.0),
                child: Card(
                  elevation: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Your Body Metrics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _primaryColor)),
                        const Divider(height: 20),
                        Row(
                          children: [
                            Expanded(child: _buildTextField(_weightController, 'Weight (kg)')),
                            const SizedBox(width: 15),
                            Expanded(child: _buildTextField(_heightController, 'Height (cm)')),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // BUTTON TO TRIGGER CALCULATION
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _recalculateAndScalePlan,
                            icon: const Icon(Icons.calculate_outlined, color: Colors.white),
                            label: const Text('Calculate & Scale Plan', style: TextStyle(fontSize: 16, color: Colors.white)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _accentColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        _buildCalorieMatchDisplay(_targetCalories, isCalorieMatch),
                      ],
                    ),
                  ),
                ),
              ),

              // --- 2. MACRONUTRIENT SUMMARY (Uses Scaled Values) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMacroInfo('Protein', _scaledProtein, _primaryColor),
                    _buildMacroInfo('Carbs', _scaledCarbs, Colors.blue.shade600),
                    _buildMacroInfo('Fats', _scaledFats, Colors.orange.shade800),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),
              
              // --- 3. MEALS LIST ---
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 10, 20.0, 0),
                child: Text('Your Scaled Meal Plan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _primaryColor)),
              ),
              const SizedBox(height: 16),
              
              if (meals.isEmpty)
                Center(child: Text('No meal plan available.', style: TextStyle(color: Colors.grey.shade600)))
              else
                ...meals.asMap().entries.map((entry) {
                  final index = entry.key;
                  final mealData = entry.value as Map<String, dynamic>;
                  final IconData icon = IconData(mealData['iconCode'] ?? 58212, fontFamily: 'MaterialIcons');
                  
                  return _buildMealExpansionTile(
                    index: index,
                    mealName: mealData['name'] ?? '',
                    description: mealData['description'] ?? '',
                    details: mealData['details'] ?? 'No detail breakdown available.', 
                    icon: icon,
                    isCompleted: _mealCompleted[index],
                    onToggle: _toggleMealCompletion,
                  );
                }).toList(),
              const SizedBox(height: 30),
            ]),
          ),
        ],
      ),
    );
  }

  // --- HELPER WIDGETS (Unchanged) ---

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: _backgroundColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: _accentColor, width: 2.0)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }

  Widget _buildCalorieMatchDisplay(int planCalories, bool isCalorieMatch) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCalorieMatch ? _successColor.withOpacity(0.15) : _accentColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(isCalorieMatch ? Icons.check_circle_outline : Icons.warning_amber_rounded, color: isCalorieMatch ? _successColor : _accentColor),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plan Calories: $planCalories kcal',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _primaryColor),
                ),
                Text(
                  _calculatedBMR == 0.0 
                    ? 'Click Calculate to check plan fit.' 
                    : isCalorieMatch 
                      ? 'Plan is perfect for your estimated needs!' 
                      : 'Plan may be off by ${(_calculatedBMR - planCalories).round().abs()} kcal from your needs.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroInfo(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildMealExpansionTile({
    required int index, 
    required String mealName, 
    required String description, 
    required String details, 
    required IconData icon, 
    required bool isCompleted,
    required Function(int) onToggle,
  }) {
    return Card(
      elevation: 4, 
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: _primaryColor),
        ),
        title: Text(
          mealName, 
          style: TextStyle(
            fontSize: 18, 
            fontWeight: FontWeight.bold, 
            color: isCompleted ? _successColor : _primaryColor,
            decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
          )
        ),
        trailing: InkWell(
          onTap: () => onToggle(index),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? _successColor : Colors.grey.shade300,
            ),
            child: Icon(Icons.check, color: isCompleted ? Colors.white : Colors.grey.shade600, size: 20),
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(description, style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.5)),
          const SizedBox(height: 15),
          
          Text('Detailed Breakdown:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _accentColor)),
          const SizedBox(height: 8),
          Text(details, style: TextStyle(fontSize: 15, color: Colors.black87, height: 1.5)), 
        ],
      ),
    );
  }
}