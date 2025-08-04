// lib/repositories/criminal_repository.dart
import 'dart:convert';
import 'package:security_alert_app_mobile/api/api_service.dart';
import 'package:security_alert_app_mobile/models/criminal_model.dart';

class CriminalRepository {
  final ApiService _apiService = ApiService();

  // Récupère la liste de tous les criminels
  Future<List<Criminal>> getCriminals() async {
    final response = await _apiService.get('criminals');
    // Notre API Laravel renvoie une pagination, on prend la liste 'data'
    final data = jsonDecode(response.body)['data'] as List;
    return data.map((criminalJson) => Criminal.fromJson(criminalJson)).toList();
  }

  // Récupère les détails d'un seul criminel par son ID
  Future<Criminal> getCriminalById(int id) async {
    final response = await _apiService.get('criminals/$id');
    final data = jsonDecode(response.body);
    return Criminal.fromJson(data);
  }
  
  // Poste un signalement pour un criminel
  Future<void> reportCriminal(int id, double latitude, double longitude, String? message) async {
      final body = {
          'latitude': latitude,
          'longitude': longitude,
          if (message != null && message.isNotEmpty) 'message': message,
      };
      await _apiService.post('criminals/$id/report', body);
  }
}