import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/firestore_service.dart';
import 'member_detail_screen.dart';

class MembersListScreen extends StatefulWidget {
  const MembersListScreen({super.key});

  @override
  State<MembersListScreen> createState() => _MembersListScreenState();
}

class _MembersListScreenState extends State<MembersListScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<Map<String, dynamic>>> _usersFuture;
  
  // Initialize to an empty list to prevent runtime null/empty list errors
  List<Map<String, dynamic>> _allUsers = []; 
  List<Map<String, dynamic>> _filteredUsers = [];
  
  final TextEditingController _searchController = TextEditingController();

  // MODERN DESIGN CHANGE: New Colors
  final Color _primaryColor = const Color(0xFF004D40); // Deep Teal
  final Color _backgroundColor = const Color(0xFFF5F5F5);
  final Color _accentColor = const Color(0xFFFF6347);

  @override
  void initState() {
    super.initState();
    _usersFuture = _firestoreService.getAllUsers();
    // Start listening for changes immediately
    _searchController.addListener(_filterUsers);
  }

  // MODIFIED: Ensure filtering logic is safe even if _allUsers is temporarily empty.
  void _filterUsers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      // Filter the main list (_allUsers)
      _filteredUsers = _allUsers.where((user) {
        final username = user['username']?.toString().toLowerCase() ?? '';
        final email = user['email']?.toString().toLowerCase() ?? '';
        return username.contains(query) || email.contains(query);
      }).toList();
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor, 
      appBar: AppBar(
        title: const Text('All Members'),
        backgroundColor: _primaryColor, 
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search by Name or Email',
                prefixIcon: Icon(Icons.search, color: _primaryColor),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0), borderSide: BorderSide.none), 
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _usersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error loading members.', style: TextStyle(color: _accentColor)));
                }
                
                // IMPORTANT: Initialize or update _allUsers on successful data fetch
                if (snapshot.hasData && _allUsers.isEmpty) {
                   // This ensures _allUsers is set only once after data is fetched
                   _allUsers = snapshot.data!;
                   // Then call filter to initialize _filteredUsers based on current search (which is likely empty)
                   // The call is inside a setState to trigger a rebuild with the results
                   WidgetsBinding.instance.addPostFrameCallback((_) {
                       _filterUsers(); 
                   });
                }
                
                if (_filteredUsers.isEmpty && snapshot.hasData && _searchController.text.isEmpty) {
                   return Center(child: Text('No members found.', style: TextStyle(color: _accentColor)));
                }
                
                if (_filteredUsers.isEmpty && _searchController.text.isNotEmpty) {
                    return Center(child: Text('No results found for "${_searchController.text}".', style: TextStyle(color: Colors.grey.shade600)));
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8.0),
                  itemCount: _filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = _filteredUsers[index];
                    final String? profilePicUrl = user['profilePictureUrl'];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 24,
                          backgroundColor: _primaryColor.withOpacity(0.1),
                          backgroundImage: profilePicUrl != null ? CachedNetworkImageProvider(profilePicUrl) : null,
                          child: profilePicUrl == null ? Icon(Icons.person, color: _primaryColor, size: 28) : null,
                        ),
                        title: Text(user['username'] ?? 'No Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(user['email'] ?? 'No Email', style: TextStyle(color: Colors.grey.shade600)),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => MemberDetailScreen(userData: user),
                          ));
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}