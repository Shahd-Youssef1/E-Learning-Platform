import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BiometricAuthService {
  static final LocalAuthentication _auth = LocalAuthentication();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  static const String _prefEnabledKey = 'eduflow_biometric_enabled';
  static const String _storageEmailKey = 'eduflow_bio_email';
  static const String _storagePasswordKey = 'eduflow_bio_password';

  /// Check whether this device supports biometric authentication
  static Future<bool> isDeviceSupported() async {
    if (kIsWeb) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return supported || canCheck;
    } catch (e) {
      debugPrint('Biometric support check note: $e');
      return false;
    }
  }

  /// Return available biometric types (Face ID, Fingerprint, etc.)
  static Future<List<BiometricType>> getAvailableBiometrics() async {
    if (kIsWeb) return const [];
    try {
      return await _auth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('Available biometrics note: $e');
      return const [];
    }
  }

  /// Whether Face ID is among the available biometrics
  static Future<bool> hasFaceId() async {
    final types = await getAvailableBiometrics();
    return types.contains(BiometricType.face);
  }

  /// Check whether biometric login is enabled and has saved encrypted credentials
  static Future<bool> isEnabled() async {
    if (kIsWeb) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final enabled = prefs.getBool(_prefEnabledKey) ?? false;
      if (!enabled) return false;

      final email = await _storage.read(key: _storageEmailKey);
      final password = await _storage.read(key: _storagePasswordKey);
      return email != null &&
          email.isNotEmpty &&
          password != null &&
          password.isNotEmpty;
    } catch (e) {
      debugPrint('Biometric isEnabled note: $e');
      return false;
    }
  }

  /// Check if biometric login is already enabled for a specific email
  static Future<bool> isEnabledForEmail(String email) async {
    if (!await isEnabled()) return false;
    try {
      final savedEmail = await _storage.read(key: _storageEmailKey);
      return savedEmail?.trim().toLowerCase() == email.trim().toLowerCase();
    } catch (_) {
      return false;
    }
  }

  /// Prompt user for biometric verification, then save credentials encrypted
  static Future<bool> enableBiometric({
    required String email,
    required String password,
    required bool isArabic,
  }) async {
    if (kIsWeb) return false;
    try {
      final verified = await _auth.authenticate(
        localizedReason: isArabic
            ? 'قم بتأكيد هويتك بالبصمة أو الوجه لتفعيل الدخول السريع'
            : 'Verify with Fingerprint or Face ID to enable quick sign-in',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );

      if (!verified) return false;

      await _storage.write(key: _storageEmailKey, value: email.trim());
      await _storage.write(key: _storagePasswordKey, value: password.trim());
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefEnabledKey, true);
      return true;
    } catch (e) {
      debugPrint('Enable biometric error: $e');
      return false;
    }
  }

  /// Disable biometric login and wipe stored encrypted credentials
  static Future<void> disableBiometric() async {
    try {
      await _storage.delete(key: _storageEmailKey);
      await _storage.delete(key: _storagePasswordKey);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefEnabledKey, false);
    } catch (e) {
      debugPrint('Disable biometric note: $e');
    }
  }

  /// Authenticate using Fingerprint / Face ID and return stored credentials
  static Future<({String email, String password})?>
      authenticateAndGetCredentials({required bool isArabic}) async {
    if (kIsWeb) return null;
    try {
      final verified = await _auth.authenticate(
        localizedReason: isArabic
            ? 'سجّل الدخول باستخدام البصمة أو Face ID'
            : 'Sign in with Fingerprint or Face ID',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );

      if (!verified) return null;

      final email = await _storage.read(key: _storageEmailKey);
      final password = await _storage.read(key: _storagePasswordKey);
      if (email == null ||
          email.isEmpty ||
          password == null ||
          password.isEmpty) {
        return null;
      }

      return (email: email, password: password);
    } catch (e) {
      debugPrint('Biometric authenticate error: $e');
      return null;
    }
  }
}
