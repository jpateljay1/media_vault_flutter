import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';

class PinAuthScreen extends StatefulWidget {
  const PinAuthScreen({super.key});

  @override
  State<PinAuthScreen> createState() => _PinAuthScreenState();
}

class _PinAuthScreenState extends State<PinAuthScreen> with TickerProviderStateMixin {
  String _inputPin = '';
  String? _storedPin;
  bool _isSettingPin = false;
  String _confirmPin = '';
  bool _isConfirming = false;
  bool _isLoading = true;
  String _message = 'Enter your PIN';

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
  }

  Future<void> _checkPinStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _storedPin = prefs.getString('vault_pin');
    if (mounted) {
      setState(() {
        _isSettingPin = _storedPin == null;
        _message = _isSettingPin ? 'Create a 4-digit PIN' : 'Enter your PIN';
        _isLoading = false;
      });
    }
  }

  void _onNumberTap(String number) {
    if (_inputPin.length < 4) {
      setState(() {
        _inputPin += number;
      });

      if (_inputPin.length == 4) {
        _processPin();
      }
    }
  }

  void _onDelete() {
    if (_inputPin.isNotEmpty) {
      setState(() {
        _inputPin = _inputPin.substring(0, _inputPin.length - 1);
      });
    }
  }

  Future<void> _processPin() async {
    if (_isSettingPin) {
      if (!_isConfirming) {
        // First step of setting PIN
        setState(() {
          _confirmPin = _inputPin;
          _inputPin = '';
          _isConfirming = true;
          _message = 'Confirm your PIN';
        });
      } else {
        // Confirmation step
        if (_inputPin == _confirmPin) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('vault_pin', _inputPin);
          _navigateToHome();
        } else {
          setState(() {
            _inputPin = '';
            _message = 'PINs do not match. Try again.';
            _isConfirming = false;
          });
        }
      }
    } else {
      // Regular auth
      if (_inputPin == _storedPin) {
        _navigateToHome();
      } else {
        setState(() {
          _inputPin = '';
          _message = 'Incorrect PIN. Try again.';
        });
      }
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF11111B),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFCBA6F7))),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF11111B),
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFCBA6F7).withValues(alpha: 0.1),
              ),
              child: const Icon(Icons.lock_person_rounded, color: Color(0xFFCBA6F7), size: 48),
            ),
            const SizedBox(height: 24),
            Text(
              _message,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            // PIN Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                bool isFilled = index < _inputPin.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? const Color(0xFFCBA6F7) : Colors.transparent,
                    border: Border.all(color: const Color(0xFFCBA6F7), width: 2),
                    boxShadow: isFilled
                        ? [BoxShadow(color: const Color(0xFFCBA6F7).withValues(alpha: 0.5), blurRadius: 10)]
                        : [],
                  ),
                );
              }),
            ),
            const Spacer(flex: 2),
            // Keypad
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                children: [
                  _buildRow(['1', '2', '3']),
                  const SizedBox(height: 20),
                  _buildRow(['4', '5', '6']),
                  const SizedBox(height: 20),
                  _buildRow(['7', '8', '9']),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const SizedBox(width: 80), // Placeholder
                      _buildNumberButton('0'),
                      SizedBox(
                        width: 80,
                        child: IconButton(
                          onPressed: _onDelete,
                          icon: const Icon(Icons.backspace_rounded, color: Colors.white54, size: 28),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(List<String> numbers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: numbers.map((n) => _buildNumberButton(n)).toList(),
    );
  }

  Widget _buildNumberButton(String number) {
    return InkWell(
      onTap: () => _onNumberTap(number),
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.05),
        ),
        child: Center(
          child: Text(
            number,
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
