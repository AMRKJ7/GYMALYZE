import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/firestore_service.dart';

class StretchingScreen extends StatefulWidget {
  const StretchingScreen({super.key});

  @override
  State<StretchingScreen> createState() => _StretchingScreenState();
}

class _StretchingScreenState extends State<StretchingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Map<String, dynamic>>> _stretchesFuture;

  List<Map<String, dynamic>> _dynamicStretches = [];
  List<Map<String, dynamic>> _staticStretches = [];

  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _stretchesFuture = _firestoreService.getStretches();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        title: const Text('Stretching Guide'),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          indicatorColor: _accentColor, // Vibrant Coral indicator
          labelColor: _accentColor,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Warm-up (Dynamic)'),
            Tab(text: 'Cool-down (Static)'),
          ],
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _stretchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: _accentColor));
          }
          if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No stretches found.', style: TextStyle(color: _accentColor)));
          }

          final allStretches = snapshot.data!;
          _dynamicStretches = allStretches.where((s) => s['category'] == 'Dynamic').toList();
          _staticStretches = allStretches.where((s) => s['category'] == 'Static').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildStretchList(_dynamicStretches),
              _buildStretchList(_staticStretches),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStretchList(List<Map<String, dynamic>> stretches) {
    if (stretches.isEmpty) {
      return Center(child: Text('No stretches in this category.', style: TextStyle(color: Colors.grey.shade600)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: stretches.length,
      itemBuilder: (context, index) {
        final stretch = stretches[index];
        final String title = stretch['title'] ?? 'No Title';
        final String description = stretch['description'] ?? 'No Description';
        final String? gifUrl = stretch['gifUrl'];

        // MODERN DESIGN CHANGE: Elevated Card with ExpansionTile
        return Card(
          elevation: 4, // Elevated
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          child: ExpansionTile(
            // Use accent color for the leading icon to draw attention
            iconColor: _accentColor, 
            collapsedIconColor: _primaryColor,
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: _primaryColor.withOpacity(0.1),
              child: gifUrl != null
                  ? ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: gifUrl,
                        width: 56, height: 56, fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(child: Icon(Icons.fitness_center_outlined, color: Colors.grey)),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                    )
                  : Icon(Icons.accessibility_new, color: _primaryColor),
            ),
            title: Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17, color: _primaryColor)),
            subtitle: Text('Tap for instructions', style: TextStyle(color: Colors.grey.shade600)),
            childrenPadding: const EdgeInsets.all(16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Instructions:',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: _accentColor),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey.shade700),
              ),
            ],
          ),
        );
      },
    );
  }
}