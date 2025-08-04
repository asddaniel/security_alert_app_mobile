// // lib/providers/survival_profile_provider.dart
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:security_alert_app_mobile/services/storage_service.dart';

// class SurvivalProfileNotifier extends StateNotifier<AsyncValue<SurvivalProfile>> {
//   final StorageService _storageService;

//   SurvivalProfileNotifier(this._storageService) : super(const AsyncValue.loading()) {
//     loadProfile();
//   }

//   Future<void> loadProfile() async {
//     try {
//       final profile = await _storageService.getSurvivalProfile();
//       state = AsyncValue.data(profile);
//     } catch (e, st) {
//       state = AsyncValue.error(e, st);
//     }
//   }

//   Future<void> updateProfile(SurvivalProfile newProfile) async {
//     // Met à jour l'UI immédiatement pour une meilleure réactivité
//     state = AsyncValue.data(newProfile);
//     // Sauvegarde en arrière-plan
//     await _storageService.saveSurvivalProfile(newProfile);
//   }
// }

// final survivalProfileProvider = StateNotifierProvider<SurvivalProfileNotifier, AsyncValue<SurvivalProfile>>((ref) {
//   return SurvivalProfileNotifier(StorageService());
// });