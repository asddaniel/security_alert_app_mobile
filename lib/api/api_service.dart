import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:security_alert_app_mobile/config/app_constants.dart';
import 'package:security_alert_app_mobile/services/storage_service.dart';

class ApiService {
  final StorageService _storageService = StorageService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storageService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}/$endpoint');
    final response = await http.post(
      url,
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    _handleResponse(response);
    return response;
  }
    Future<http.Response> put(String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${AppConstants.apiBaseUrl}/$endpoint');
    final response = await http.put(
      url,
      headers: await _getHeaders(),
      body: jsonEncode(body),
    );
    _handleResponse(response);
    return response;
  }
  
  Future<http.Response> get(String endpoint) async {
     final url = Uri.parse('${AppConstants.apiBaseUrl}/$endpoint');
     final response = await http.get(url, headers: await _getHeaders());
     _handleResponse(response);
     return response;
  }

  // Ajoutez les méthodes put, delete etc. si nécessaire

  void _handleResponse(http.Response response) {
    if (response.statusCode >= 400) {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Une erreur est survenue');
    }
  }
}