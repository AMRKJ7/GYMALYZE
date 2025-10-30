import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Map<String, dynamic> exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  Widget build(BuildContext context) {
    final String name = exercise['name'] ?? 'No Name';
    final String? gifUrl = exercise['gifUrl'];
    final String instructions = exercise['instructions'] ?? 'No instructions available.';
    final String difficulty = exercise['difficulty'] ?? 'N/A';
    final String muscleGroup = exercise['muscleGroup'] ?? 'N/A';
    // Splits instructions by step number (e.g., "1. First step 2. Second step")
    final List<String> instructionSteps = instructions.split(RegExp(r'\d+\.\s*')).where((s) => s.trim().isNotEmpty).toList();

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: CustomScrollView(
        slivers: [
          // MODERN DESIGN CHANGE: Collapsing App Bar with image/GIF
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            backgroundColor: _primaryColor, // Deep Teal when collapsed
            flexibleSpace: FlexibleSpaceBar(
              title: Text(name, style: const TextStyle(shadows: [Shadow(blurRadius: 10, color: Colors.black)])),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  gifUrl != null
                      ? CachedNetworkImage(
                          imageUrl: gifUrl,
                          width: double.infinity,
                          height: 300.0,
                          fit: BoxFit.cover,
                          progressIndicatorBuilder: (context, url, downloadProgress) => 
                              Center(child: CircularProgressIndicator(value: downloadProgress.progress, color: _accentColor)),
                          errorWidget: (context, url, error) => const Icon(Icons.error, color: Colors.red, size: 50),
                        )
                      : Container(color: Colors.grey[200]),
                  // Subtle gradient overlay for better text readability on top
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(0.0, 0.5),
                        end: Alignment(0.0, 0.0),
                        colors: <Color>[Color(0x60000000), Color(0x00000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Content that scrolls below the app bar
          SliverList(
            delegate: SliverChildListDelegate([
              Container(
                padding: const EdgeInsets.all(20.0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Chips Section
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _buildDetailChip(muscleGroup, _primaryColor), // Deep Teal for Group
                        _buildDetailChip(difficulty, _accentColor), // Coral for Difficulty
                      ],
                    ),
                    const SizedBox(height: 30),
                    
                    // Instructions Section
                    Text('Instructions', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _primaryColor)),
                    const SizedBox(height: 10),
                    
                    ...instructionSteps.asMap().entries.map((entry) {
                        int idx = entry.key;
                        String step = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // MODERN DESIGN: Accent colored step marker
                              CircleAvatar(
                                radius: 14, 
                                backgroundColor: _accentColor.withOpacity(0.15), 
                                child: Text('${idx + 1}', style: TextStyle(fontWeight: FontWeight.bold, color: _accentColor, fontSize: 12))
                              ),
                              const SizedBox(width: 15),
                              Expanded(child: Text(step, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87))),
                            ],
                          ),
                        );
                    }),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  // MODERN DESIGN CHANGE: Chip Helper
  Widget _buildDetailChip(String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(value, style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.bold)),
    );
  }
}