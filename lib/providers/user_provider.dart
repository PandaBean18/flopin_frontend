import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/app_user.dart';

class UserProvider extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:3000/api/v1', 
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
    headers: {'Content-Type': 'application/json'},
  ));

  AppUser? _profileUser;
  bool _isLoading = false;

  AppUser? get profileUser => _profileUser;
  bool get isLoading => _isLoading;

  Future<void> fetchUserProfile(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dio.get('/users/$userId');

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