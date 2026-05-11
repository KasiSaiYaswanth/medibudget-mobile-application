import 'dart:io';
import 'package:safe_device/safe_device.dart';
import 'package:local_auth/local_auth.dart';

/// Service to handle mobile security checks (Root, Jailbreak, Emulator, etc.)
class SecurityService {
  final LocalAuthentication _auth = LocalAuthentication();
  
  /// Performs comprehensive security scan.
  /// Returns a map of security issues if any.
  Future<Map<String, bool>> performSecurityCheck() async {
    bool isRooted = false;
    
    if (Platform.isAndroid || Platform.isIOS) {
       isRooted = await SafeDevice.isJailBroken;
    }

    final isRealDevice = await SafeDevice.isRealDevice;
    final isEmulator = !isRealDevice;

    return {
      'rooted': isRooted,
      'emulator': isEmulator,
      'secure': !isRooted,
    };
  }

  /// Blocks app execution if security criteria are not met.
  Future<void> enforceSecurity() async {
    final status = await performSecurityCheck();
    if (status['rooted'] == true) {
      throw Exception('SECURITY_VIOLATION: Rooted/Jailbroken device detected.');
    }
  }

  /// Authenticate using biometrics
  Future<bool> authenticateWithBiometrics() async {
    try {
      final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();

      if (!canAuthenticate) return false;

      return await _auth.authenticate(
        localizedReason: 'Please authenticate to access your medical data',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allow PIN/Pattern fallback for better compatibility
          useErrorDialogs: true,
        ),
      );
    } catch (e) {
      return false;
    }
  }
}
