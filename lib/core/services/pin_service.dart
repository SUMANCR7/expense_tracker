import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinService {
  final FlutterSecureStorage _storage = FlutterSecureStorage();

  // save PIN securely

  Future<void> savePin(String pin) async {
    await _storage.write(key: 'app_pin', value: pin);
  }

  // Check whether a PIN already exists.

  Future<bool> hasPin() async {
    final pin = await _storage.read(key: 'app_pin');

    return pin != null;
  }

  // Verify entered PIN
  Future<bool> verifyPin(String enteredPin) async {
    final savedPin = await _storage.read(key: 'app_pin');
    return savedPin == enteredPin;
  }

  // Delete saved PIN
  Future<void> removePin() async {
    await _storage.delete(key: 'app_pin');
  }

  // Check whether App Lock is enable
  Future<bool> isAppLockEnabled() async {
    final status = await _storage.read(key: 'app_lock_enabled');

    // Maintain compatibility with previously saved PINs.
    if (status == null) {
      return await hasPin();
    }
    return status == 'true';
  }

  // Enable or disable App Lock
  Future<void> setAppLockEnabled(bool enabled) async {
    await _storage.write(key: 'app_lock_enabled', value: enabled.toString());
  }
}
