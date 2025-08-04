// lib/providers/profile_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/models/profile_settings_model.dart';
import 'package:security_alert_app_mobile/repositories/settings_repository.dart';
import 'package:security_alert_app_mobile/services/storage_service.dart';

class ProfileNotifier extends StateNotifier<AsyncValue<ProfileSettings>> {
  final SettingsRepository _settingsRepository;
  final StorageService _storageService;

  ProfileNotifier(this._settingsRepository, this._storageService) : super(const AsyncValue.loading()) {
    loadProfile();
  }

  Future<void> loadProfile() async {
    state = const AsyncValue.loading();
    try {
      final localSettingsMap = await _storageService.getSurvivalProfileAsMap();
      final remoteSettings = await _settingsRepository.getRemoteSettings();

      final fullProfile = ProfileSettings(
        activeMode: localSettingsMap['activeMode'] as SurveillanceMode,
        guardianDetectFall: localSettingsMap['guardianDetectFall'] as bool,
        guardianDetectShake: localSettingsMap['guardianDetectShake'] as bool,
        sentinelInactivityDurationMinutes: localSettingsMap['sentinelInactivityDurationMinutes'] as int,
        distressCodeTapCount: localSettingsMap['distressCodeTapCount'] as int,
        alertMessage: remoteSettings.alertMessage,
        emergencyContacts: remoteSettings.emergencyContacts,
      );
      
      state = AsyncValue.data(fullProfile);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateProfile(ProfileSettings newProfile) async {
    state = AsyncValue.data(newProfile); // Mise à jour optimiste
    
    try {
      await _storageService.saveSurvivalProfileFromSettings(newProfile);
      await _settingsRepository.updateRemoteSettings(newProfile);
    } catch (e) {
      // En cas d'erreur, on pourrait recharger l'ancien profil pour annuler
      loadProfile(); 
      rethrow;
    }
  }
}

final settingsRepositoryProvider = Provider((ref) => SettingsRepository());

final profileProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<ProfileSettings>>((ref) {
  return ProfileNotifier(ref.watch(settingsRepositoryProvider), StorageService());
});