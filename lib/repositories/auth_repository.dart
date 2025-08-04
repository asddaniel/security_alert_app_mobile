// lib/repositories/auth_repository.dart
import 'dart:convert';
import 'package:security_alert_app_mobile/api/api_service.dart';
import 'package:security_alert_app_mobile/models/user_model.dart';
import 'package:security_alert_app_mobile/services/storage_service.dart';

class AuthRepository {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  Future<(User, String)> login(String email, String password) async {
    final response = await _apiService.post('login', {
      'email': email,
      'password': password,
    });
    
    final data = jsonDecode(response.body);
    final user = User.fromJson(data['user']);
    final String token = data['token'];

    await _storageService.saveToken(token);
    return (user, token);
  }

  Future<void> logout() async {
    try {
      await _apiService.post('logout', {});
    } catch (e) {
      // Même si l'appel échoue, on déconnecte localement
      print("Erreur de déconnexion serveur (token peut-être déjà expiré): $e");
    } finally {
      await _storageService.deleteToken();
    }
  }

  Future<User?> getMe() async {
    final token = await _storageService.getToken();
    if (token == null) return null;
    
    try {
      final response = await _apiService.get('user');
      return User.fromJson(jsonDecode(response.body)['user']);
    } catch(e) {
      // Si le token est invalide, on le supprime
      await _storageService.deleteToken();
      return null;
    }
  }
}