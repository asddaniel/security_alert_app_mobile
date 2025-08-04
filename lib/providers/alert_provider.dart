// lib/providers/alert_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:security_alert_app_mobile/api/api_service.dart';

class AlertNotifier extends StateNotifier<bool> {
  final ApiService _apiService;
  AlertNotifier(this._apiService) : super(false); // l'état est 'isTriggering'

  Future<void> triggerManualAlert() async {
    state = true; // Début du déclenchement
    
    Position? position;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception('Permissions de localisation refusées.');
      }
      position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    } catch (e) {
      print('Manual Trigger: Could not get location. $e');
      // On continue sans position
    }
    
    try {
      await _apiService.post('survival-alert/trigger', {
        if (position != null) 'latitude': position.latitude,
        if (position != null) 'longitude': position.longitude,
      });
    } finally {
      state = false; // Fin du déclenchement
    }
  }
}

final alertProvider = StateNotifierProvider<AlertNotifier, bool>((ref) {
  return AlertNotifier(ApiService());
});