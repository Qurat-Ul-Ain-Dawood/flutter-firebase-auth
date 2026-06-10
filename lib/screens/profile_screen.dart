import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();
  
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      User? currentUser = _authService.currentUser;
      if (currentUser != null) {
        Map<String, dynamic>? data = await _firestoreService.getUserProfile(currentUser.uid);
        setState(() {
          _userData = data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'No user logged in.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load user profile.';
        _isLoading = false;
      });
    }
  }

  Future<void> _logOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.purpleAccent),
            onPressed: _logOut,
            tooltip: 'Log Out',
          ),
          const SizedBox(width: 8),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0C29), Color(0xFF2C0B42)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: _isLoading
              ? const CircularProgressIndicator(color: Colors.purpleAccent)
              : _errorMessage.isNotEmpty
                  ? Text(_errorMessage, style: const TextStyle(color: Colors.redAccent))
                  : _userData == null
                      ? const Text('No profile data found.', style: TextStyle(color: Colors.white70))
                      : Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.05),
                                  border: Border.all(color: Colors.purpleAccent.withOpacity(0.5), width: 3),
                                  boxShadow: [
                                    BoxShadow(color: Colors.purpleAccent.withOpacity(0.3), blurRadius: 20)
                                  ],
                                ),
                                child: const Icon(Icons.person, size: 60, color: Colors.purpleAccent),
                              ),
                              const SizedBox(height: 32),
                              Text(
                                '${_userData!['name'] ?? 'N/A'}',
                                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.purpleAccent.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${_userData!['email'] ?? 'N/A'}',
                                  style: const TextStyle(fontSize: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
        ),
      ),
    );
  }
}
