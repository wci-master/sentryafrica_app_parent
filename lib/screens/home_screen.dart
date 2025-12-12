import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'qr_display_screen.dart';
import 'login_screen.dart';
import 'change_password_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _guardian;
  List<dynamic> _pupils = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _apiService.getGuardianDetails();
    if (mounted) {
      setState(() {
        _guardian = data;
        if (data != null && data['pupils'] is List) {
          _pupils = data['pupils'];
        }
        _isLoading = false;
      });
    }
  }

  // Helper to fix image URLs (Same as Guard App)
  String? _buildImageUrl(String? relativePath) {
    if (relativePath == null || relativePath.isEmpty) return null;
    if (relativePath.startsWith('http')) return relativePath;
    // Replace 'api' with 'storage' to point to public folder
    final String base = ApiService.baseUrl.replaceAll('/api', '/storage');
    if (relativePath.startsWith('/')) return "$base$relativePath";
    return "$base/$relativePath";
  }

  Future<void> _handleLogout() async {
    await _apiService.logout();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        // --- NEW: Show Guardian Photo in AppBar ---
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.white,
            backgroundImage: _buildImageUrl(_guardian?['photo_url']) != null
                ? NetworkImage(_buildImageUrl(_guardian?['photo_url'])!)
                : null,
            child: _guardian?['photo_url'] == null
                ? const Icon(Icons.person, color: Color(0xFF004a99))
                : null,
          ),
        ),
        title: const Text('My Dashboard'),
        backgroundColor: const Color(0xFF004a99),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'password') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePasswordScreen(),
                  ),
                );
              } else if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'password',
                child: ListTile(
                  leading: Icon(Icons.lock),
                  title: Text('Change Password'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Welcome, ${_guardian?['full_name'] ?? 'Guardian'}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Select the pupils you want to pick up today:",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: _pupils.isEmpty
                        ? const Center(
                            child: Text("No pupils linked to your account."),
                          )
                        : ListView.builder(
                            itemCount: _pupils.length,
                            itemBuilder: (context, index) {
                              final pupil = _pupils[index];
                              return Card(
                                elevation: 2,
                                margin: const EdgeInsets.only(bottom: 12),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFF004a99),
                                    backgroundImage:
                                        _buildImageUrl(pupil['photo_url']) !=
                                            null
                                        ? NetworkImage(
                                            _buildImageUrl(pupil['photo_url'])!,
                                          )
                                        : null,
                                    child: pupil['photo_url'] == null
                                        ? const Icon(
                                            Icons.person,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  title: Text(
                                    pupil['full_name'] ?? 'Unknown',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    pupil['school_class'] != null
                                        ? pupil['school_class']['name']
                                        : "No Class",
                                  ),
                                  trailing: Checkbox(
                                    value: true,
                                    onChanged: (val) {},
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const QrDisplayScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.qr_code),
                      label: const Text(
                        "Generate Pickup Code",
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF004a99),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
