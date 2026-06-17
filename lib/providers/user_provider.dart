import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/app_user.dart';
import '../services/api_client.dart';

class UserProvider extends ChangeNotifier {
  late final ApiClient _apiClient;
  void updateClient(ApiClient client) => _apiClient = client;

  AppUser? _profileUser;
  bool _isLoading = false;

  AppUser? get profileUser => _profileUser;
  bool get isLoading => _isLoading;

  Future<void> fetchUserProfile(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiClient.dio.get('/users/$userId');

      if (response.statusCode == 200) {
        _profileUser = AppUser.fromJson(response.data);
      }
    } on DioException catch (e) {
      debugPrint('[API PROFILE OUTAGE] GET /users/:id failed: ${e.message}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSession() {
    _profileUser = null;
    notifyListeners();
  }
}