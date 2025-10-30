import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:carousel_slider/carousel_slider.dart';

// FIX: Ensure these relative paths are EXACTLY correct for your project
import '../feedback/feedback_screen.dart'; 
import '../notifications/notifications_screen.dart';
import '../plans/diet_plans_screen.dart'; // <<< CONFIRMED PATH
import '../plans/workout_plans_screen.dart';
import '../progress/track_progress_screen.dart';
import '../../widgets/menu_card.dart'; // Import the MenuCard widget

class HomeScreen extends StatefulWidget {
  // FIX: Removed 'const' for static analysis compatibility
  const HomeScreen({super.key}); 

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _username = 'Member';
  
  // MODERN DESIGN CHANGE: Color Palette
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _accentColor = const Color(0xFFFF6347); // Vibrant Coral
  final Color _backgroundColor = const Color(0xFFF5F5F5);

  final List<Map<String, String>> motivationalBanners = const [
    {
      'imageUrl':
          'https://images.pexels.com/photos/841130/pexels-photo-841130.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
      'quote': 'Strength Within, Pride Without.'
    },
    {
      'imageUrl':
          'https://images.pexels.com/photos/1552242/pexels-photo-1552242.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1',
      'quote': 'Sweat Today, Shine Tomorrow.'
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchUsername();
  }

  Future<void> _fetchUsername() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists && mounted) {
          setState(() {
            _username = userDoc.data()?['username'] ?? 'Member';
          });
        }
      } catch (e) {
        // print("Error fetching username: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final String capitalizedName = _username.isNotEmpty
        ? _username[0].toUpperCase() + _username.substring(1)
        : 'Member';

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar:
          AppBar(toolbarHeight: 0, backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- MODERN HEADER SECTION ---
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello,',
                        style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                      ),
                      Text(
                        capitalizedName,
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          color: _primaryColor,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.2), blurRadius: 5)],
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.notifications_none_outlined,
                        size: 30,
                        color: _accentColor,
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const NotificationsScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // --- IMAGE BANNER SECTION ---
            CarouselSlider.builder(
              itemCount: motivationalBanners.length,
              options: CarouselOptions(
                height: 180.0,
                autoPlay: true, 
                autoPlayInterval: const Duration(seconds: 8), 
                enlargeCenterPage: true,
                viewportFraction: 0.9,
                pageSnapping: true,
              ),
              itemBuilder: (context, itemIndex, pageViewIndex) {
                final bannerData = motivationalBanners[itemIndex];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 5.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)],
                    image: DecorationImage(
                      image: NetworkImage(bannerData['imageUrl']!),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.center,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          bannerData['quote']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18.0,
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),

            // --- MENU CARD LIST SECTION (ADMIN STYLE) ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Tools',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _primaryColor),
                  ),
                  const SizedBox(height: 20),
                  
                  // 1. Workout Plans
                  MenuCard(
                    title: 'View Workout Plans',
                    subtitle: 'Find your current schedule and discover new plans.',
                    icon: Icons.fitness_center_outlined,
                    gradient: LinearGradient(colors: [_primaryColor.withOpacity(0.7), _primaryColor]),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const WorkoutPlansScreen())),
                  ),
                  const SizedBox(height: 15),
                  
                  // 2. Diet Plans
                  MenuCard(
                    title: 'View Diet Plans',
                    subtitle: 'Access your nutritional goals and daily meal guides.',
                    icon: Icons.restaurant_menu_outlined,
                    gradient: LinearGradient(colors: [Colors.green.shade400, Colors.green.shade700]),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const DietPlansScreen())),
                  ),
                  const SizedBox(height: 15),
                  
                  // 3. Track Progress
                  MenuCard(
                    title: 'Track Your Progress',
                    subtitle: 'Log workouts, view history, and monitor your stats.',
                    icon: Icons.show_chart_rounded,
                    gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade700]),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TrackProgressScreen())),
                  ),
                  const SizedBox(height: 15),
                  
                  // 4. Give Feedback
                  MenuCard(
                    title: 'Give Feedback',
                    subtitle: 'Share your experience to help us customize your journey.',
                    icon: Icons.chat_bubble_outline_rounded,
                    gradient: LinearGradient(colors: [_accentColor.withOpacity(0.7), _accentColor]),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const FeedbackScreen())),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

