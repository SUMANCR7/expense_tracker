import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:money_tracker/core/services/biometric_service.dart';
import 'package:money_tracker/core/services/pin_service.dart';

class PinUnlockScreen extends StatefulWidget {
  const PinUnlockScreen({super.key});

  @override
  State<PinUnlockScreen> createState() => _PinUnlockScreenState();
}

class _PinUnlockScreenState extends State<PinUnlockScreen> {
  final _pinController = TextEditingController();
  final BiometricService _biometricService = BiometricService();

  bool _isBiometricAvailable = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final isAvailable = await _biometricService.isAvailable();

    print('Biometric Available: $isAvailable');

    if (!mounted) return;

    setState(() {
      _isBiometricAvailable = isAvailable;
    });
  }

  Future<void> _authenticateWithBiometrics() async {
    setState(() {
      _isLoading = true;
      _errrorMessage = null;
    });
    try {
      final isAuthenticated = await _biometricService.authenticate();
      if (!mounted) return;

      if (isAuthenticated) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errrorMessage = 'Biometric authentication failed.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  final PinService _pinService = PinService();

  String? _errrorMessage;
  bool _isLoading = false;

  Future<void> _verifyPin() async {
    final enteredPin = _pinController.text;

    if (enteredPin.length != 4) {
      setState(() {
        _errrorMessage = 'Enter your 4-digit PIN';
      });
      return;
    }
    setState(() {
      _isLoading = true;
      _errrorMessage = null;
    });

    try {
      final isCorrect = await _pinService.verifyPin(enteredPin);
      if (!mounted) return;

      if (isCorrect) {
        Navigator.pop(context, true);
      } else {
        setState(() {
          _errrorMessage = 'Incorrect PIN. Try again.';
          _pinController.clear();
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errrorMessage = 'Something went wrong. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _pinController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline, size: 75),
                SizedBox(height: 24),

                Text(
                  'App Locked',
                  style: TextStyle(fontSize: 25, fontWeight: .bold),
                ),
                SizedBox(height: 10),

                Text('Enter your PIN to contineous'),

                SizedBox(height: 30),

                TextField(
                  controller: _pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Enter PIN',
                    border: OutlineInputBorder(),
                    counterText: '',
                    errorText: _errrorMessage,
                  ),
                  onSubmitted: (_) => _verifyPin(),
                ),
                SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _verifyPin,
                    child: _isLoading
                        ? CircularProgressIndicator()
                        : Text('Unlock'),
                  ),
                ),
                if (_isBiometricAvailable) ...[
                  SizedBox(height: 20),
                  Text('OR'),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading
                          ? null
                          : _authenticateWithBiometrics,
                      icon: Icon(Icons.fingerprint),
                      label: Text('Unlock with Fingerprint'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
