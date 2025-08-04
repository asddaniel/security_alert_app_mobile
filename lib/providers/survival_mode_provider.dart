// lib/providers/survival_mode_provider.dart

import 'dart:async';
import 'package:flutter_activity_recognition/flutter_activity_recognition.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:security_alert_app_mobile/services/permission_service.dart';

// État de l'activité pour l'UI
class ActivityState {
  final String type;
  final String confidence;
  ActivityState({this.type = 'INCONNU', this.confidence = 'BASSE'});
}

// État complet de l'écran de survie
class SurvivalScreenState {
  final bool isServiceRunning;
  final bool isLoading;
  final ActivityState currentActivity;

  SurvivalScreenState({
    this.isServiceRunning = false,
    this.isLoading = false,
    required this.currentActivity,
  });

  SurvivalScreenState copyWith({
    bool? isServiceRunning,
    bool? isLoading,
    ActivityState? currentActivity,
  }) {
    return SurvivalScreenState(
      isServiceRunning: isServiceRunning ?? this.isServiceRunning,
      isLoading: isLoading ?? this.isLoading,
      currentActivity: currentActivity ?? this.currentActivity,
    );
  }
}

class SurvivalNotifier extends StateNotifier<SurvivalScreenState> {
  final FlutterBackgroundService _service = FlutterBackgroundService();
  final PermissionService _permissionService = PermissionService();
  StreamSubscription? _serviceStateSubscription;
  StreamSubscription? _activityUpdateSubscription;

  SurvivalNotifier() : super(SurvivalScreenState(isLoading: true, currentActivity: ActivityState())) {
    _init();
  }

  Future<void> _init() async {
    // Commence avec l'état 'loading' et récupère l'état initial
    state = state.copyWith(isLoading: true);
    final isRunning = await _service.isRunning();
    state = SurvivalScreenState(isServiceRunning: isRunning, currentActivity: ActivityState());

    // S'abonne aux changements d'état du service (start/stop)
    _serviceStateSubscription = _service.on('running').listen((event) {
      final running = event?['running'] ?? false;
      if (mounted) { // Vérifie si le notifier est toujours actif
        state = state.copyWith(isServiceRunning: running);
      }
    });

    // S'abonne aux mises à jour d'activité envoyées par le service
    _activityUpdateSubscription = _service.on('update').listen((event) {
      if (event != null && event.containsKey('activity_type') && mounted) {
        final confidenceIndex = event['confidence'] as int? ?? 0;
        final confidenceString = ['BASSE', 'MOYENNE', 'HAUTE'][confidenceIndex];
        state = state.copyWith(
          currentActivity: ActivityState(
            type: event['activity_type'] as String,
            confidence: confidenceString,
          ),
        );
      }
    });
  }

  Future<bool> startService() async {
    state = state.copyWith(isLoading: true);
    final permissionsGranted = await _permissionService.requestSurvivalModePermissions();
    if (!permissionsGranted) {
      state = state.copyWith(isLoading: false);
      return false;
    }
    await _service.startService();
    // La mise à jour de 'isServiceRunning' sera gérée par le listener
    state = state.copyWith(isLoading: false);
    return true;
  }

  void stopService() {
    _service.invoke('stopService');
    // La mise à jour de 'isServiceRunning' sera gérée par le listener
  }

  @override
  void dispose() {
    _serviceStateSubscription?.cancel();
    _activityUpdateSubscription?.cancel();
    super.dispose();
  }
}

// Le provider unique pour l'UI de survie
final survivalProvider = StateNotifierProvider<SurvivalNotifier, SurvivalScreenState>((ref) {
  return SurvivalNotifier();
});