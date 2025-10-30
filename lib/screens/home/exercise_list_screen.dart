import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/firestore_service.dart';
import 'exercise_detail_screen.dart';

class ExerciseListScreen extends StatefulWidget {
  final String muscleGroup;
  const ExerciseListScreen({super.key, required this.muscleGroup});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Map<String, dynamic>>> _exercisesFuture;

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _exercisesFuture = _firestoreService.getExercisesByMuscleGroup(widget.muscleGroup);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: Text('${widget.muscleGroup} Exercises'),
        backgroundColor: _primaryColor, // Deep Teal
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _exercisesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _accentColor));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No exercises found for this category.', style: TextStyle(color: Colors.grey.shade600)));
          }

          final exercises = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: exercises.length,
            itemBuilder: (context, index) {
              final exercise = exercises[index];
              final String name = exercise['name'] ?? 'No Name';
              final String difficulty = exercise['difficulty'] ?? 'N/A';
              final String? gifUrl = exercise['gifUrl'];

              // MODERN DESIGN CHANGE: Elevated Card with improved Row layout
              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => ExerciseDetailScreen(exercise: exercise),
                    ));
                  },
                  child: Row(
                    children: [
                      // GIF Preview Area
                      Container(
                        width: 100,
                        height: 100,
                        color: _primaryColor.withOpacity(0.1),
                        child: gifUrl != null
                            ? CachedNetworkImage(
                                imageUrl: gifUrl,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Center(child: CircularProgressIndicator(strokeWidth: 2.0, color: _primaryColor)),
                                errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, color: Colors.grey),
                              )
                            : Icon(Icons.image_not_supported, color: Colors.grey),
                      ),
                      // Exercise Details
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(15.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: _primaryColor,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Difficulty Chip
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: _getDifficultyColor(difficulty).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  difficulty,
                                  style: TextStyle(
                                    color: _getDifficultyColor(difficulty),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 15.0),
                        child: Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey.shade400),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
  
  // Helper to color-code difficulty
  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green.shade600;
      case 'intermediate':
        return _accentColor;
      case 'expert':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }
}