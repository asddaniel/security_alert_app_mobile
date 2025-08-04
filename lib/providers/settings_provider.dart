
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:security_alert_app_mobile/services/storage_service.dart';
// import 'package:security_alert_app_mobile/models/survival_alert_model.dart';
// import 'package:security_alert_app_mobile/repositories/settings_repository.dart';

// class SettingsNotifier extends StateNotifier<AsyncValue<TriggerSettings>> {
//   final StorageService _storageService;

//   SettingsNotifier(this._storageService) : super(const AsyncValue.loading()) {
//     _loadSettings();
//   }

//   Future<void> _loadSettings() async {
//     try {
//       final settings = await _storageService.getTriggerSettings();
//       state = AsyncValue.data(settings);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }

//   Future<void> updateSettings(TriggerSettings newSettings) async {
//     state = AsyncValue.data(newSettings); // Met à jour l'UI immédiatement
//     await _storageService.saveTriggerSettings(newSettings);
//   }
// }

// final settingsProvider = StateNotifierProvider<SettingsNotifier, AsyncValue<TriggerSettings>>((ref) {
//   return SettingsNotifier(StorageService());
// });

// // --- Notifier pour la config de l'Alerte de Survie ---
// class SurvivalAlertSettingsNotifier extends StateNotifier<AsyncValue<SurvivalAlertSettings>> {
//   final SettingsRepository _repository;

//   SurvivalAlertSettingsNotifier(this._repository) : super(const AsyncValue.loading()) {
//     loadSettings();
//   }

//   Future<void> loadSettings() async {
//     try {
//       final settings = await _repository.getSurvivalAlertSettings();
//       state = AsyncValue.data(settings);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }

//   Future<void> updateSettings(SurvivalAlertSettings settings) async {
//     // Affiche un état de chargement pendant la sauvegarde
//     state = const AsyncValue.loading();
//     try {
//       final updatedSettings = await _repository.updateSurvivalAlertSettings(settings);
//       state = AsyncValue.data(updatedSettings);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//       // On pourrait recharger les anciens paramètres ici pour annuler le changement visuel
//     }
//   }
// }

// // Provider pour instancier le repository
// final settingsRepositoryProvider = Provider((ref) => SettingsRepository());

// // Provider pour exposer le notifier
// final survivalAlertSettingsProvider = 
//     StateNotifierProvider<SurvivalAlertSettingsNotifier, AsyncValue<SurvivalAlertSettings>>((ref) {
//   return SurvivalAlertSettingsNotifier(ref.watch(settingsRepositoryProvider));
// });