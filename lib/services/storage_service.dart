import 'package:shared_preferences/shared_preferences.dart';
import 'package:security_alert_app_mobile/models/profile_settings_model.dart';

class StorageService {
  // Les clés restent les mêmes
  static const String _tokenKey = 'auth_token';
  static const String _activeModeKey = 'survival_active_mode';
  static const String _guardianFallKey = 'guardian_fall';
  static const String _guardianShakeKey = 'guardian_shake';
  static const String _sentinelDurationKey = 'sentinel_duration';
  static const String _distressTapsKey = 'distress_taps';
  
  // ===================================================================
  // ==   MÉTHODE STATIQUE POUR LE SERVICE EN ARRIÈRE-PLAN    ==
  // ===================================================================
  static Future<ProfileSettings> getSurvivalProfileForService() async {
    // Cette méthode est autonome et n'a pas besoin d'une instance de StorageService.
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_activeModeKey) ?? 'none';
    
    return ProfileSettings(
      activeMode: SurveillanceMode.values.firstWhere((e) => e.name == modeName, orElse: () => SurveillanceMode.none),
      guardianDetectFall: prefs.getBool(_guardianFallKey) ?? true,
      guardianDetectShake: prefs.getBool(_guardianShakeKey) ?? true,
      sentinelInactivityDurationMinutes: prefs.getInt(_sentinelDurationKey) ?? 5,
      distressCodeTapCount: prefs.getInt(_distressTapsKey) ?? 3,
      // Note: Le message et les contacts ne sont pas nécessaires dans l'isolate,
      // car ils sont utilisés par l'API au moment de l'envoi, pas pour la détection.
      // Le déclenchement envoie juste un signal, l'API récupère les détails.
    );
  }

  // Les méthodes d'instance restent disponibles pour le reste de l'application (via Riverpod)
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> deleteToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<void> saveSurvivalProfileFromSettings(ProfileSettings profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeModeKey, profile.activeMode.name);
    await prefs.setBool(_guardianFallKey, profile.guardianDetectFall);
    await prefs.setBool(_guardianShakeKey, profile.guardianDetectShake);
    await prefs.setInt(_sentinelDurationKey, profile.sentinelInactivityDurationMinutes);
    await prefs.setInt(_distressTapsKey, profile.distressCodeTapCount);
  }

  Future<Map<String, dynamic>> getSurvivalProfileAsMap() async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_activeModeKey) ?? 'none';
    return {
      'activeMode': SurveillanceMode.values.firstWhere((e) => e.name == modeName, orElse: () => SurveillanceMode.none),
      'guardianDetectFall': prefs.getBool(_guardianFallKey) ?? true,
      'guardianDetectShake': prefs.getBool(_guardianShakeKey) ?? true,
      'sentinelInactivityDurationMinutes': prefs.getInt(_sentinelDurationKey) ?? 5,
      'distressCodeTapCount': prefs.getInt(_distressTapsKey) ?? 3,
    };
  }

   Future<void> saveSurvivalProfile(ProfileSettings profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_activeModeKey, profile.activeMode.name);
    await prefs.setBool(_guardianFallKey, profile.guardianDetectFall);
    await prefs.setBool(_guardianShakeKey, profile.guardianDetectShake);
    await prefs.setInt(_sentinelDurationKey, profile.sentinelInactivityDurationMinutes);
    await prefs.setInt(_distressTapsKey, profile.distressCodeTapCount);
  }
    Future<ProfileSettings> getSurvivalProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final modeName = prefs.getString(_activeModeKey) ?? 'none';
    return ProfileSettings(
      activeMode: SurveillanceMode.values.firstWhere((e) => e.name == modeName, orElse: () => SurveillanceMode.none),
      guardianDetectFall: prefs.getBool(_guardianFallKey) ?? true,
      guardianDetectShake: prefs.getBool(_guardianShakeKey) ?? true,
      sentinelInactivityDurationMinutes: prefs.getInt(_sentinelDurationKey) ?? 5,
      distressCodeTapCount: prefs.getInt(_distressTapsKey) ?? 3,
    );
  }
}