import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SecurityLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const SecurityLockScreen({super.key, required this.onUnlocked});

  @override
  State<SecurityLockScreen> createState() => _SecurityLockScreenState();
}

class _SecurityLockScreenState extends State<SecurityLockScreen> {
  final AuthService _authService = AuthService.instance;

  String _enteredPin = '';
  String? _storedPin;
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _initLockScreen();
  }

  Future<void> _initLockScreen() async {
    final pin = await _authService.getPinCode();
    if (mounted) {
      setState(() {
        _storedPin = pin;
        _isLoading = false;
      });
    }
    // Automatically trigger Biometrics / Fingerprint / Face Unlock on open
    _triggerBiometricAuth();
  }

  Future<void> _triggerBiometricAuth() async {
    final authenticated = await _authService.authenticateWithBiometrics(
      reason: 'Scan Fingerprint or Face to unlock ParkFlow Mobility',
    );
    if (authenticated && mounted) {
      widget.onUnlocked();
    }
  }

  void _onKeyPress(String digit) {
    if (_enteredPin.length < 4) {
      setState(() {
        _enteredPin += digit;
        _errorMessage = '';
      });

      if (_enteredPin.length == 4) {
        _verifyPin();
      }
    }
  }

  void _onBackspace() {
    if (_enteredPin.isNotEmpty) {
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _errorMessage = '';
      });
    }
  }

  void _verifyPin() {
    final targetPin = _storedPin ?? '1234'; // Default PIN fallback if not custom set
    if (_enteredPin == targetPin) {
      widget.onUnlocked();
    } else {
      setState(() {
        _enteredPin = '';
        _errorMessage = 'Incorrect PIN code. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF17365D),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Security Shield Avatar
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.security_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'ParkFlow Security Lock',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Scan Fingerprint, Face ID or Enter 4-Digit PIN',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                      const SizedBox(height: 28),

                      // PIN Code Display Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (index) {
                          final isFilled = index < _enteredPin.length;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isFilled ? Colors.greenAccent : Colors.white24,
                              border: Border.all(
                                color: isFilled ? Colors.greenAccent : Colors.white54,
                                width: 2,
                              ),
                            ),
                          );
                        }),
                      ),

                      if (_errorMessage.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          _errorMessage,
                          style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                      const SizedBox(height: 32),

                      // Keypad Matrix
                      Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildKeyPadButton('1'),
                              _buildKeyPadButton('2'),
                              _buildKeyPadButton('3'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildKeyPadButton('4'),
                              _buildKeyPadButton('5'),
                              _buildKeyPadButton('6'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildKeyPadButton('7'),
                              _buildKeyPadButton('8'),
                              _buildKeyPadButton('9'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Biometric Trigger Button (Fingerprint & Face Lock)
                              IconButton(
                                iconSize: 32,
                                icon: const Icon(Icons.fingerprint, color: Colors.greenAccent),
                                onPressed: _triggerBiometricAuth,
                                tooltip: 'Scan Fingerprint / Face ID',
                              ),
                              _buildKeyPadButton('0'),
                              IconButton(
                                iconSize: 28,
                                icon: const Icon(Icons.backspace_outlined, color: Colors.white70),
                                onPressed: _onBackspace,
                                tooltip: 'Backspace',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildKeyPadButton(String digit) {
    return InkWell(
      onTap: () => _onKeyPress(digit),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.1),
          border: Border.all(color: Colors.white24),
        ),
        child: Text(
          digit,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
