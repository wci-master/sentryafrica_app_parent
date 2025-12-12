import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Import QR package
import '../services/api_service.dart';
import 'dart:async'; // For the timer

class QrDisplayScreen extends StatefulWidget {
  const QrDisplayScreen({super.key});

  @override
  State<QrDisplayScreen> createState() => _QrDisplayScreenState();
}

class _QrDisplayScreenState extends State<QrDisplayScreen> {
  final _apiService = ApiService();
  String? _code;
  bool _isLoading = true;
  String _errorMessage = '';

  // Timer Logic
  Timer? _timer;
  int _timeLeft = 300; // 5 minutes in seconds

  @override
  void initState() {
    super.initState();
    _generateCode();
  }

  @override
  void dispose() {
    _timer?.cancel(); // Stop timer when leaving screen
    super.dispose();
  }

  Future<void> _generateCode() async {
    final code = await _apiService.generatePickupCode();

    if (mounted) {
      setState(() {
        if (code != null) {
          _code = code;
          _startTimer();
        } else {
          _errorMessage = "Failed to generate code. Check internet.";
        }
        _isLoading = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _timer?.cancel();
      }
    });
  }

  String get _formattedTime {
    final minutes = (_timeLeft / 60).floor();
    final seconds = _timeLeft % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Pickup Code'),
        backgroundColor: const Color(0xFF004a99),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: _isLoading
              ? const CircularProgressIndicator()
              : _errorMessage.isNotEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(_errorMessage, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _errorMessage = '';
                        });
                        _generateCode();
                      },
                      child: const Text("Try Again"),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Show this code to the Guard",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- REAL QR CODE ---
                    QrImageView(
                      data: _code!, // The actual string from API
                      version: QrVersions.auto,
                      size: 250.0,
                      foregroundColor: Colors.black,
                    ),

                    const SizedBox(height: 16),
                    Text(
                      _code!, // Show the text code below just in case
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- TIMER ---
                    Text(
                      "Expires in $_formattedTime",
                      style: TextStyle(
                        fontSize: 20,
                        color: _timeLeft < 60 ? Colors.red : Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 48),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                      child: const Text('Done', style: TextStyle(fontSize: 18)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
