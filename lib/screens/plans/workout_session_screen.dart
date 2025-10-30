import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class WorkoutSessionScreen extends StatefulWidget {
  final Map<String, dynamic> plan;
  const WorkoutSessionScreen({super.key, required this.plan});

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  late List<bool> _completedExercises;
  final List<String> _motivationQuotes = [
    "Great job!", "Keep pushing!", "You've got this!", "Almost there!", "One more rep!", "Beast mode!", "Feel the burn!"
  ];

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _successColor = Colors.green.shade600;
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  // FIX: Safely retrieve and cast exercises to prevent runtime errors
  late final List<Map<String, dynamic>> _exercises = 
      (widget.plan['exercises'] as List<dynamic>? ?? [])
      .cast<Map<String, dynamic>>();

  @override
  void initState() {
    super.initState();
    _completedExercises = List<bool>.filled(_exercises.length, false);
  }

  // Function to show the YouTube video in a popup
  void _showVideoPopup(String youtubeId) {
    YoutubePlayerController controller = YoutubePlayerController(
      initialVideoId: youtubeId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        titlePadding: const EdgeInsets.all(12),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("Exercise Demo", style: TextStyle(fontSize: 18)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).pop()),
          ],
        ),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.9,
          child: YoutubePlayer(
            controller: controller,
            showVideoProgressIndicator: true,
            progressIndicatorColor: _accentColor,
            aspectRatio: 16 / 9,
          ),
        ),
      ),
    ).whenComplete(() {
      controller.dispose();
    });
  }
  
  // Function to show a congratulatory popup
  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Workout Complete!", style: TextStyle(color: _successColor, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration, color: _successColor, size: 60),
            const SizedBox(height: 16),
            const Text("Congratulations! You've crushed your workout. Rest well and see you next time.", textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
              Navigator.of(context).pop(); // Go back to the workout plan list
            },
            child: Text("Awesome!", style: TextStyle(color: _accentColor, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String planName = widget.plan['title'] ?? 'Workout Session';
    final bool allDone = _completedExercises.isNotEmpty && !_completedExercises.contains(false);

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text(planName),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _exercises.length,
              itemBuilder: (context, index) {
                final exercise = _exercises[index]; // Use the safely cast list
                final String exerciseName = exercise['name'] ?? 'Unknown';
                final String reps = exercise['reps']?.toString() ?? '0';
                final int sets = exercise['sets'] ?? 0;
                final String? youtubeId = exercise['youtubeId'];
                final bool isCompleted = _completedExercises[index];

                // MODERN DESIGN CHANGE: Clean Exercise Card
                return Card(
                  elevation: isCompleted ? 2 : 5, 
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: isCompleted ? BorderSide(color: _successColor.withOpacity(0.5), width: 2) : BorderSide.none,
                  ),
                  color: isCompleted ? _successColor.withOpacity(0.05) : Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // YouTube video thumbnail and play button
                        if (youtubeId != null)
                          _buildThumbnail(youtubeId),
                        if (youtubeId != null) const SizedBox(width: 16),

                        // Exercise details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                exerciseName, 
                                style: TextStyle(
                                  fontSize: 18, 
                                  fontWeight: FontWeight.bold, 
                                  color: isCompleted ? _successColor : _primaryColor,
                                  decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$sets sets of $reps reps', 
                                style: TextStyle(
                                  fontSize: 16, 
                                  color: isCompleted ? _successColor : Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Checkbox (Custom Checkmark Icon)
                        InkWell(
                          onTap: () {
                            setState(() {
                              _completedExercises[index] = !isCompleted;
                            });
                            if (!isCompleted) {
                              final quote = (_motivationQuotes..shuffle()).first;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(quote), 
                                  backgroundColor: _successColor,
                                  duration: const Duration(seconds: 2)
                                ),
                              );
                            }
                          },
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isCompleted ? _successColor : Colors.grey.shade300,
                              border: isCompleted ? Border.all(color: _successColor, width: 2) : null,
                            ),
                            child: isCompleted 
                              ? const Icon(Icons.check, color: Colors.white, size: 24)
                              : Icon(Icons.check, color: Colors.grey.shade600, size: 24),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // "Finish Workout" button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: allDone ? _showCompletionDialog : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: allDone ? _accentColor : Colors.grey.shade400,
                  disabledBackgroundColor: Colors.grey.shade400,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 5,
                ),
                child: Text(
                  allDone ? 'FINISH WORKOUT!' : 'Complete All Exercises', 
                  style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  // Helper widget for the thumbnail
  Widget _buildThumbnail(String youtubeId) {
    return InkWell(
      onTap: () => _showVideoPopup(youtubeId),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.0),
            child: Image.network(
              YoutubePlayer.getThumbnail(videoId: youtubeId),
              height: 80,
              width: 120,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 80, width: 120, color: Colors.grey.shade200, child: const Icon(Icons.videocam_off, color: Colors.grey),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withOpacity(0.6),
            ),
            child: Icon(Icons.play_arrow_rounded, color: Colors.white, size: 30),
          ),
        ],
      ),
    );
  }
}