import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();
  static const String _biometricsKey = "biometrics_enabled_flag";

  /// Checks if hardware supports biometrics and has enrolled accounts.
  Future<bool> isHardwareSupported() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate =
          canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
      return canAuthenticate;
    } on PlatformException catch (_) {
      return false;
    }
  }

  /// Checks if biometric login toggle has been enabled by the user in settings.
  Future<bool> isEnabledInSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_biometricsKey) ?? false;
  }

  /// Enable or disable biometric authentication option.
  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricsKey, enabled);
  }

  /// Perform authentication. Returns true if successful.
  Future<bool> authenticate({required String localizedReason}) async {
    final bool supported = await isHardwareSupported();
    if (!supported) return false;

    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly:
              false, // fallback to PIN/Passcode if face/fingerprint fails
        ),
      );
    } on PlatformException catch (_) {
      return false;
    }
  }
}
