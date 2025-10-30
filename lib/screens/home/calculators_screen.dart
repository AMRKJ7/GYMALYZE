import 'package:flutter/material.dart';
import 'dart:math';

class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key});
  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen> {
  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  // --- STATE FOR BMI ---
  final _bmiHeightController = TextEditingController();
  final _bmiWeightController = TextEditingController();
  double? _bmiResult;
  String _bmiCategory = '';

  // --- STATE FOR BMR ---
  final _bmrHeightController = TextEditingController();
  final _bmrWeightController = TextEditingController();
  final _bmrAgeController = TextEditingController();
  String _bmrGender = 'Male';
  double _activityMultiplier = 1.375; // Default to Lightly Active
  double? _bmrResult;

  // --- STATE FOR 1RM ---
  final _ormWeightController = TextEditingController();
  final _ormRepsController = TextEditingController();
  double? _ormResult;

  @override
  void dispose() {
    _bmiHeightController.dispose();
    _bmiWeightController.dispose();
    _bmrHeightController.dispose();
    _bmrWeightController.dispose();
    _bmrAgeController.dispose();
    _ormWeightController.dispose();
    _ormRepsController.dispose();
    super.dispose();
  }

  // --- CALCULATION LOGIC (Unchanged) ---

  void _calculateBmi() {
    final double h = double.tryParse(_bmiHeightController.text) ?? 0;
    final double w = double.tryParse(_bmiWeightController.text) ?? 0;
    if (h > 0 && w > 0) {
      final double bmi = w / pow(h / 100, 2);
      setState(() {
        _bmiResult = bmi;
        if (bmi < 18.5) {
          _bmiCategory = 'Underweight';
        } else if (bmi < 25) _bmiCategory = 'Normal';
        else if (bmi < 30) _bmiCategory = 'Overweight';
        else _bmiCategory = 'Obese';
      });
    }
  }

  void _calculateBmr() {
    final double h = double.tryParse(_bmrHeightController.text) ?? 0;
    final double w = double.tryParse(_bmrWeightController.text) ?? 0;
    final int age = int.tryParse(_bmrAgeController.text) ?? 0;
    if (h > 0 && w > 0 && age > 0) {
      double baseBmr;
      // Harris-Benedict Equation for BMR calculation
      if (_bmrGender == 'Male') {
        baseBmr = 88.362 + (13.397 * w) + (4.799 * h) - (5.677 * age);
      } else {
        baseBmr = 447.593 + (9.247 * w) + (3.098 * h) - (4.330 * age);
      }
      setState(() {
        _bmrResult = baseBmr * _activityMultiplier;
      });
    }
  }

  void _calculateOrm() {
    final double w = double.tryParse(_ormWeightController.text) ?? 0;
    final int reps = int.tryParse(_ormRepsController.text) ?? 0;
    // Brzycki Formula for 1RM estimation
    if (w > 0 && reps > 0) {
      final double orm = w * (36 / (37 - reps));
      setState(() => _ormResult = orm);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      appBar: AppBar(
        title: const Text('Fitness Calculators'),
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- BMI CALCULATOR CARD ---
            _buildCalculatorCard(
              title: 'Body Mass Index (BMI)',
              icon: Icons.scale_outlined,
              child: Column(
                children: [
                  _buildTextField(_bmiHeightController, 'Your Height (cm)', Icons.height),
                  const SizedBox(height: 16),
                  _buildTextField(_bmiWeightController, 'Your Weight (kg)', Icons.monitor_weight_outlined),
                ],
              ),
              onCalculate: _calculateBmi,
              resultWidget: _bmiResult != null
                  ? _buildResultDisplay(
                      'Your BMI is ${_bmiResult!.toStringAsFixed(1)}',
                      _bmiCategory,
                      _getBmiColor(_bmiResult!), // Dynamic color based on result
                    )
                  : null,
            ),
            const SizedBox(height: 24),

            // --- BMR CALCULATOR CARD ---
            _buildCalculatorCard(
              title: 'Daily Calorie Needs (BMR)',
              icon: Icons.local_fire_department_outlined,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_bmrHeightController, 'Height (cm)', Icons.height)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextField(_bmrWeightController, 'Weight (kg)', Icons.monitor_weight_outlined)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _buildTextField(_bmrAgeController, 'Age', Icons.cake_outlined)),
                      const SizedBox(width: 16),
                      // MODERN DESIGN CHANGE: Segmented button styled with accent color
                      Expanded(
                        child: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'Male', label: Text('Male', style: TextStyle(fontSize: 14))),
                            ButtonSegment(value: 'Female', label: Text('Female', style: TextStyle(fontSize: 14)))
                          ],
                          selected: {_bmrGender},
                          onSelectionChanged: (s) => setState(() => _bmrGender = s.first),
                          style: ButtonStyle(
                            backgroundColor: MaterialStateProperty.resolveWith<Color?>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.selected)) {
                                  return _primaryColor.withOpacity(0.9);
                                }
                                return Colors.white; 
                              },
                            ),
                            foregroundColor: MaterialStateProperty.resolveWith<Color?>(
                              (Set<MaterialState> states) {
                                if (states.contains(MaterialState.selected)) {
                                  return Colors.white;
                                }
                                return Colors.black87; 
                              },
                            ),
                            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.0),
                                side: BorderSide(color: _primaryColor.withOpacity(0.5)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // MODERN DESIGN CHANGE: Dropdown styled with accent color
                  DropdownButtonFormField<double>(
                    value: _activityMultiplier,
                    items: const [
                      DropdownMenuItem(value: 1.2, child: Text("Sedentary (Little to no exercise)")),
                      DropdownMenuItem(value: 1.375, child: Text("Lightly active (1-3 days/week)")),
                      DropdownMenuItem(value: 1.55, child: Text("Moderately active (3-5 days/week)")),
                      DropdownMenuItem(value: 1.725, child: Text("Very active (6-7 days/week)")),
                    ],
                    onChanged: (val) => setState(() => _activityMultiplier = val!),
                    decoration: _getInputDecoration(
                      labelText: 'Activity Level',
                      icon: Icons.directions_run_outlined,
                      accentColor: _accentColor,
                    ),
                  ),
                ],
              ),
              onCalculate: _calculateBmr,
              resultWidget: _bmrResult != null
                  ? _buildBmrAdviceCard(_bmrResult!)
                  : null,
            ),
            const SizedBox(height: 24),

            // --- 1RM CALCULATOR CARD ---
            _buildCalculatorCard(
              title: 'One-Rep Max (1RM) Est.',
              icon: Icons.fitness_center,
              child: Column(
                children: [
                  _buildTextField(_ormWeightController, 'Weight Lifted (kg)', Icons.monitor_weight_outlined),
                  const SizedBox(height: 16),
                  _buildTextField(_ormRepsController, 'Repetitions (1-12)', Icons.repeat),
                ],
              ),
              onCalculate: _calculateOrm,
              resultWidget: _ormResult != null
                  ? _buildResultDisplay(
                      'Your Estimated 1RM is',
                      '${_ormResult!.toStringAsFixed(1)} kg',
                      _primaryColor, // Deep Teal for 1RM result
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  // --- NEW AND IMPROVED HELPER WIDGETS ---

  // Helper to determine color based on BMI result
  Color _getBmiColor(double bmi) {
    if (bmi < 18.5) return Colors.blue.shade400;
    if (bmi < 25) return Colors.green.shade600;
    if (bmi < 30) return _accentColor;
    return Colors.red.shade600;
  }

  Widget _buildBmrAdviceCard(double bmr) {
    int maintenance = bmr.round();
    int weightLoss = (maintenance - 400).clamp(1000, 10000); // Prevent unrealistically low numbers
    int weightGain = maintenance + 400;
    return Card( // MODERN DESIGN CHANGE: Use Card for elevation
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Daily Calorie Goals", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _primaryColor)),
            const Divider(height: 20),
            _buildAdviceRow("Lose Weight", "~$weightLoss kcal / day", Colors.blue.shade700),
            _buildAdviceRow("Maintain Weight", "~$maintenance kcal / day", Colors.green.shade700),
            _buildAdviceRow("Gain Weight", "~$weightGain kcal / day", _accentColor),
          ],
        ),
      ),
    );
  }

  Widget _buildAdviceRow(String goal, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(goal, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  // MODERN DESIGN CHANGE: Result display now uses full card style
  Widget _buildResultDisplay(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: valueColor.withOpacity(0.1), 
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: valueColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 16, color: Colors.grey.shade700)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 26, color: valueColor)),
        ],
      ),
    );
  }

  // MODERN DESIGN CHANGE: Calculator Card - uses subtle colors and elevation
  Widget _buildCalculatorCard({
    required String title, required IconData icon,
    required Widget child, required VoidCallback onCalculate,
    Widget? resultWidget,
  }) {
    return Card(
      elevation: 6, // Increased elevation
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: _primaryColor, size: 32),
              const SizedBox(width: 12),
              Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _primaryColor)),
            ]),
            const Divider(height: 30, thickness: 1.5),
            child,
            const SizedBox(height: 30),
            // MODERN DESIGN CHANGE: Calculate button uses accent color
            ElevatedButton(
              onPressed: onCalculate,
              style: ElevatedButton.styleFrom(
                backgroundColor: _accentColor, 
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 4,
              ),
              child: const Text('Calculate', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            if (resultWidget != null) ...[
              const Divider(height: 40, thickness: 1.5),
              resultWidget,
            ],
          ],
        ),
      ),
    );
  }

  // MODERN DESIGN CHANGE: Text Field - uses clean, rounded style
  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.black87),
      decoration: _getInputDecoration(
        labelText: label,
        icon: icon,
        accentColor: _accentColor,
      ),
    );
  }

  // Input Decoration Helper Function for Consistency
  InputDecoration _getInputDecoration({required String labelText, required IconData icon, required Color accentColor}) {
    return InputDecoration(
      labelText: labelText,
      prefixIcon: Icon(icon, color: _primaryColor.withOpacity(0.7)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide(color: accentColor, width: 2.0)),
    );
  }
}