import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'dart:io';

class AuthProvider extends ChangeNotifier {
  final Dio _authDio = Dio(BaseOptions(
    baseUrl: 'http://localhost:3000/api/v1',
    connectTimeout: const Duration(seconds: 5),
  ));

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    clientId: Platform.isIOS 
        ? '131403805408-8jojckpeqro5u9gor2rhbuas921dv5fp.apps.googleusercontent.com' 
        : '131403805408-r2f9slejv92r1mlk7m03gobnajophr85.apps.googleusercontent.com',
  );

  String? _accessToken;
  String? _refreshToken;
  Map<String, dynamic>? _currentUser;
  bool _isLoading = false;
  bool _hasCheckedSavedSession = false;

  bool get isAuthenticated => _accessToken != null;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get hasCheckedSavedSession => _hasCheckedSavedSession;
  String? get currentUserId => _currentUser?['id'];

  Future<void> tryAutoLogin() async {
    try {
      final savedAccess = await _secureStorage.read(key: 'access_token');
      final savedRefresh = await _secureStorage.read(key: 'refresh_token');
      
      if (savedAccess != null && savedRefresh != null) {
        _accessToken = savedAccess;
        _refreshToken = savedRefresh;
        
        final bool isValid = await rotateSessionTokens();
        if (!isValid) {
          forceLogout();
        }
      }
    } catch (e) {
      debugPrint('[SECURE STORAGE DETECTOR] Device secure storage block read failure: $e');
      forceLogout();
    } finally {
      _hasCheckedSavedSession = true;
      notifyListeners();
    }
  }

  Future<bool> signUp({
    required String username,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authDio.post('/auth/signup', data: {
        "user": {
          "username": username,
          "email": email,
          "password": password
        }
      });

      if (response.statusCode == 200) {
        await _persistTokensAndUser(response.data);
        return true;
      }
    } on DioException catch (e) {
      debugPrint('[AUTH ENGINE] Signup payload rejected: ${e.response?.data}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _authDio.post('/auth/login', data: {
        "email": email,
        "password": password
      });

      if (response.statusCode == 200) {
        await _persistTokensAndUser(response.data);
        return true;
      }
    } on DioException catch (e) {
      debugPrint('[AUTH ENGINE] Login rejected: ${e.response?.data}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  Future<bool> triggerGoogleAuthenticationFlow() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }

      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
      
      if (googleAccount == null) {
        debugPrint('[GOOGLE CRADLE] Operation terminated or abandoned by user.');
        _isLoading = false;
        notifyListeners();
        return false; // Graceful abort exit line
      }

      final GoogleSignInAuthentication googleAuth = await googleAccount.authentication;
      final String? idTokenStr = googleAuth.idToken;

      if (idTokenStr == null || idTokenStr.isEmpty) {
        throw Exception('Identity verification failed: Google did not return an id_token payload signature.');
      }

      debugPrint('[GOOGLE CRADLE] Local token extraction complete. Dispatching to FlopIn API node...');
      
      final bool success = await loginWithGoogle(idTokenStr);
      return success;

    } catch (e) {
      debugPrint('[GOOGLE DISASTER] Single Sign-On pipeline crashed: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginWithGoogle(String idToken) async {
    try {
      final response = await _authDio.post('/auth/google', data: {
        "id_token": idToken
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _persistTokensAndUser(response.data);
        return true;
      }
    } on DioException catch (e) {
      debugPrint('[AUTH CORES] API server rejected Google verification signature: ${e.response?.data}');
    }
    return false;
  }

  Future<bool> rotateSessionTokens() async {
    final tokenToUse = _refreshToken ?? await _secureStorage.read(key: 'refresh_token');
    if (tokenToUse == null) return false;

    try {
      final client = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
      final response = await client.post('/auth/refresh', data: {
        "refresh_token": tokenToUse
      });

      if (response.statusCode == 200) {
        await _persistTokensAndUser(response.data);
        return true;
      }
    } catch (e) {
      debugPrint('[SECURE OUTAGE] Token rotation failed or refresh key blacklisted on server.');
      await forceLogout();
    }
    return false;
  }

  Future<void> logOut() async {
    final tokenToClear = _refreshToken ?? await _secureStorage.read(key: 'refresh_token');
    if (tokenToClear != null) {
      try {
        await _authDio.delete('/auth/logout', data: {
          "refresh_token": tokenToClear
        });
      } catch (_) {
      }
    }
    await forceLogout();
  }

  Future<void> forceLogout() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
    
    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');
    
    notifyListeners();
  }

  Future<void> _persistTokensAndUser(Map<String, dynamic> data) async {
    _accessToken = data['access_token'];
    _refreshToken = data['refresh_token'];
    _currentUser = data['user'];

    await _secureStorage.write(key: 'access_token', value: _accessToken);
    await _secureStorage.write(key: 'refresh_token', value: _refreshToken);
  }
}