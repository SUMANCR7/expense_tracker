import 'package:flutter/material.dart';
import 'package:money_tracker/core/services/pin_service.dart';
import 'package:money_tracker/features/app_lock/presentation/screens/change_pin_screen.dart';

class AppLockSettingsScreen extends StatefulWidget {
  const AppLockSettingsScreen({super.key});

  @override
  State<AppLockSettingsScreen> createState() => _AppLockSettingsScreenState();
}

class _AppLockSettingsScreenState extends State<AppLockSettingsScreen> {
  bool _isAppLockEnabled = true;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadAppLockStatus();
  }

  Future<void> _loadAppLockStatus() async {
    final status = await PinService().isAppLockEnabled();

    if (!mounted) return;

    setState(() {
      _isAppLockEnabled = status;
    });
  }

  Future<void> _enableAppLock() async {
    String enteredPinValue = '';

    final enteredPin = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Enable App Lock'),
          content: TextField(
            //controller: pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            onChanged: (value) {
              enteredPinValue = value;
            },
            decoration: InputDecoration(
              labelText: 'Enter your existing PIN',
              counterText: '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, enteredPinValue);
              },
              child: Text('Enable'),
            ),
          ],
        );
      },
    );
    // pinController.dispose();
    if (enteredPin == null || !mounted) return;

    if (enteredPin.length != 4) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Enter a 4-digit PIN')));
      return;
    }

    final isCorrect = await PinService().verifyPin(enteredPin);

    if (!mounted) return;

    if (!isCorrect) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Incorrect PIN')));
      return;
    }
    await PinService().setAppLockEnabled(true);
    if (!mounted) return;

    setState(() {
      _isAppLockEnabled = true;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('App Lock enabled successfully')));
  }


  Future<void> _disableAppLock(BuildContext context) async {
    String enteredPinValue = '';
    final pinService = PinService();

    final enteredPin = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Verify Your PIN'),
          content: TextField(
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            onChanged: (value) {
              enteredPinValue = value;
            },
            decoration: const InputDecoration(
              labelText: 'Enter current PIN',
              counterText: '',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, enteredPinValue);
              },
              child: const Text('Continue'),
            ),
          ],
        );
      },
    );

    if (enteredPin == null || !mounted) return;

    if (enteredPin.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a 4-digit PIN')),
      );
      return;
    }

    final isCorrect = await pinService.verifyPin(enteredPin);

    if (!mounted) return;

    if (!isCorrect) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect PIN')),
      );
      return;
    }

    final shouldDisable = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Disable App Lock?'),
          content: const Text(
            'Your app will no longer require PIN or fingerprint authentication.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Disable'),
            ),
          ],
        );
      },
    );

    if (shouldDisable != true || !mounted) return;

    await pinService.setAppLockEnabled(false);

    if (!mounted) return;

    setState(() {
      _isAppLockEnabled = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('App Lock disabled successfully'),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('App Lock Settings')),
      body: Column(
        children: [
          ListTile(
            leading: Icon(Icons.lock_reset),
            title: Text('Change PIN'),
            subtitle: Text('Update your app PIN'),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ChangePinScreen()),
              );
            },
          ),

          Divider(),
          ListTile(
            leading: Icon(_isAppLockEnabled ? Icons.lock_open : Icons.lock),
            title: Text(
              _isAppLockEnabled ? 'Disable App Lock' : 'Enable App Lock',
            ),
            subtitle: Text(
              _isAppLockEnabled
                  ? 'Turn off app protection'
                  : 'Turn on app protection',
            ),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: _isAppLockEnabled
                ? () => _disableAppLock(context)
                : _enableAppLock,
          ),
        ],
      ),
    );
  }
}
