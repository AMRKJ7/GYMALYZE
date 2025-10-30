import 'package:flutter/material.dart';
// Import the reusable workout summary card from the progress folder
import '../progress/workout_summary_card.dart';
import '../../services/firestore_service.dart';

class UserProgressScreen extends StatefulWidget {
  const UserProgressScreen({super.key});

  @override
  State<UserProgressScreen> createState() => _UserProgressScreenState();
}

class _UserProgressScreenState extends State<UserProgressScreen> {
  // Create an instance of our service
  final FirestoreService _firestoreService = FirestoreService();
  // Controller for the search input field
  final TextEditingController _searchController = TextEditingController();

  // State variables to manage the search results
  bool _isLoading = false;
  List<Map<String, dynamic>> _workoutLogs = [];
  bool _hasSearched = false; // To know whether to show 'Enter an ID' or 'No results'

  // This function is called when the admin clicks the 'Search' button
  void _searchUserProgress() async {
    final userId = _searchController.text.trim();
    if (userId.isEmpty) return;

    // Set the state to show a loading indicator
    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _workoutLogs = []; // Clear previous results
    });

    // Fetch the data from Firestore
    final results = await _firestoreService.getWorkoutLogs(userId);

    // Update the state with the results and stop loading
    setState(() {
      _workoutLogs = results;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // MODERN DESIGN CHANGE: Using Deep Teal (0xFF004D40) for App Bar and Light Grey (0xFFF5F5F5) for background
  final Color _primaryColor = const Color(0xFF004D40); 
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, // MODERN DESIGN CHANGE: Background color
      appBar: AppBar(
        title: const Text('User Progress'),
        backgroundColor: _primaryColor, // MODERN DESIGN CHANGE: App Bar color
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- MODERN SEARCH BAR ---
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Enter user UID to search',
                      // MODERN DESIGN CHANGE: Minimalist, large rounded borders
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.0),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white, // White fill for better contrast
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // MODERN DESIGN CHANGE: Circular/Squarish button with accent color
                Container(
                  height: 50, // Match text field height
                  width: 50,
                  decoration: BoxDecoration(
                    color: _accentColor,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.search, color: Colors.white),
                    onPressed: _searchUserProgress,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // --- RESULTS AREA ---
            // Show a loading spinner while fetching data
            if (_isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            // If not loading, show the results or a message
            else
              Expanded(
                child: _buildResults(),
              ),
          ],
        ),
      ),
    );
  }

  // Helper widget to build the results list or show a message
  Widget _buildResults() {
    // If the admin hasn't searched yet
    if (!_hasSearched) {
      return Center(child: Text('Please enter a **Member ID** and click search.', style: TextStyle(color: Colors.grey.shade600)));
    }
    // If the admin has searched but no logs were found
    if (_workoutLogs.isEmpty) {
      return Center(child: Text('No workout logs found for this member.', style: TextStyle(color: _accentColor, fontWeight: FontWeight.bold)));
    }

    // If logs are found, display them in a list
    // MODERN DESIGN CHANGE: WorkoutSummaryCard will use a subtle color scheme.
    return ListView.builder(
      itemCount: _workoutLogs.length,
      itemBuilder: (context, index) {
        final log = _workoutLogs[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10.0), // Add vertical spacing
          child: WorkoutSummaryCard(
            title: "Workout Log", // Generic title for each log
            treadmillDist: "${log['treadmillDist'] ?? '0'} m",
            treadmillTime: "${log['treadmillTime'] ?? '0'} min",
            weightsKGs: "${log['weightsKGs'] ?? '0'} KGs",
            weightsTime: "${log['weightsTime'] ?? '0'} min",
            subtitle: 'Calories Burned',
            calories: log['calories'] ?? '0',
            // MODERN DESIGN CHANGE: Use light card color and deep primary icon color
            cardColor: Colors.white, // Keep the card clean and white
            iconColor: _primaryColor, // Use Deep Teal for icons
          ),
        );
      },
    );
  }
}