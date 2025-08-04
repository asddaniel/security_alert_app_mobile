// lib/repositories/settings_repository.dart
import 'dart:convert';
import 'package:security_alert_app_mobile/api/api_service.dart';
import 'package:security_alert_app_mobile/models/profile_settings_model.dart';

class SettingsRepository {
  final ApiService _apiService = ApiService();

  Future<ProfileSettings> getRemoteSettings() async {
    final response = await _apiService.get('survival-alert');
    final data = jsonDecode(response.body);
    return ProfileSettings(
      alertMessage: data['message'] ?? "J'ai besoin d'aide d'urgence.",
      emergencyContacts: (data['emergency_contacts'] as List? ?? [])
          .map((c) => EmergencyContact.fromJson(c)).toList(),
    );
  }

  Future<void> updateRemoteSettings(ProfileSettings settings) async {
    final body = {
      'message': settings.alertMessage,
      'emergency_contacts': settings.emergencyContacts.map((c) => c.toJson()).toList(),
    };
    await _apiService.put('survival-alert', body);
  }
}