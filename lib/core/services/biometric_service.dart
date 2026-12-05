import 'package:local_auth/local_auth.dart';

//import 'biometric_service.dart' as _auth;

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  //Check whether biometric authentication is available.

  Future<bool> isAvailable() async {
    final availableBiometrics = await _auth.getAvailableBiometrics();
    final isSupported = await _auth.isDeviceSupported();


    return isSupported && availableBiometrics.isNotEmpty;
  }

  // Authenticate using fingerprint or another supported biometric

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Authenticate to unlock Expense Tracker',
      );
    } catch (e) {
      return false;
    }
  }
}
