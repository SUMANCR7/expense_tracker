import 'package:flutter/material.dart';
import 'package:money_tracker/core/services/pin_service.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/pin_setup_screen.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/pin_unlock_screen.dart';
import 'package:money_tracker/features/transactions/presentation/screens/home_screen.dart';

class AppLockGate extends StatefulWidget {
  const AppLockGate({super.key});

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  String? _errorMessage;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startLockFlow();
    });
  }

  @override
  void didChangeAppLifeCycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ;
  }

  Future<void> _startLockFlow() async {
    try {
      while (mounted) {
        final pinService = PinService();
        final hasPin = await pinService.hasPin();
        final isEnabled = await pinService.isAppLockEnabled();

        if (!mounted) return;

        final result = await Navigator.of(context).push<bool>(
          MaterialPageRoute(
            builder: (_) {
              if (!hasPin) {
                return PinSetupScreen();
              }
              if (!isEnabled) {
                return HomeScreen();
              }
              return PinUnlockScreen();
            },
          ),
        );
        if (!mounted) return;

        if (result == true) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => HomeScreen()),
            (route) => false,
          );
          return;
        }
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Unable to check App PIN. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _errorMessage == null
            ? CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_errorMessage!),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _errorMessage = null;
                      });
                      _startLockFlow();
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
      ),
    );
  }
}
