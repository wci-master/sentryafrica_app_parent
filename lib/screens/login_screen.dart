import 'package:flutter/material.dart';
import '../services/api_service.dart'; // Import the API Service
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  // Create an instance of our API service
  final _apiService = ApiService();

  // Variable to track if we are currently loading
  bool _isLoading = false;

  // Function to handle login logic
  Future<void> _handleLogin() async {
    // 1. Close keyboard
    FocusScope.of(context).unfocus();

    // 2. Validate inputs locally
    if (_phoneController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter both phone and password')),
      );
      return;
    }

    // 3. Set loading state
    setState(() {
      _isLoading = true;
    });

    // 4. Call the API
    final success = await _apiService.login(
      _phoneController.text,
      _passwordController.text,
    );

    // 5. Stop loading
    setState(() {
      _isLoading = false;
    });

    // 6. Handle result
    if (success && mounted) {
      // Success! Go to Dashboard
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else if (mounted) {
      // Failure! Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login Failed. Check credentials or connection.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- 1. Logo & Title ---
                  const Icon(
                    Icons.security,
                    size: 80,
                    color: Color(0xFF004a99),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SentryAfrica',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF004a99),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Guardian Portal',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 48),

                  // --- 2. Inputs ---
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // --- 3. Login Button ---
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF004a99),
                        // Fixed the "deprecated withOpacity" warning:
                        disabledBackgroundColor: const Color(
                          0xFF004a99,
                        ).withValues(alpha: 0.6),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
