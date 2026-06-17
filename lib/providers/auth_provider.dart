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

  // Active getters
  bool get isAuthenticated => _accessToken != null;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get hasCheckedSavedSession => _hasCheckedSavedSession;
  String? get currentUserId => _currentUser?['id'];

  /// Silent Startup Initialization Check: Reads encrypted storage blocks on boot
  Future<void> tryAutoLogin() async {
    try {
      final savedAccess = await _secureStorage.read(key: 'access_token');
      final savedRefresh = await _secureStorage.read(key: 'refresh_token');
      
      if (savedAccess != null && savedRefresh != null) {
        _accessToken = savedAccess;
        _refreshToken = savedRefresh;
        
        // Silently request a rotated token check sequence right on launch to verify validity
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

  /// POST /auth/signup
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

  /// POST /auth/login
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
      // 1. Sign out of any cached local Google sessions to force an account picker pop-up every time
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }

      // 2. Open the system native sheet/overlay account selector interface
      final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
      
      if (googleAccount == null) {
        debugPrint('[GOOGLE CRADLE] Operation terminated or abandoned by user.');
        _isLoading = false;
        notifyListeners();
        return false; // Graceful abort exit line
      }

      // 3. Extract the security credentials authentication data container
      final GoogleSignInAuthentication googleAuth = await googleAccount.authentication;
      final String? idTokenStr = googleAuth.idToken;

      if (idTokenStr == null || idTokenStr.isEmpty) {
        throw Exception('Identity verification failed: Google did not return an id_token payload signature.');
      }

      debugPrint('[GOOGLE CRADLE] Local token extraction complete. Dispatching to FlopIn API node...');
      
      // 4. Forward the id_token token stream to your backend POST /auth/google endpoint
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

  /// Silent token rotation sequence
  Future<bool> rotateSessionTokens() async {
    // Look up refreshed memory fallbacks or re-read directly from encrypted storage if memory dropped variables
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

  /// DELETE /auth/logout
  Future<void> logOut() async {
    final tokenToClear = _refreshToken ?? await _secureStorage.read(key: 'refresh_token');
    if (tokenToClear != null) {
      try {
        await _authDio.delete('/auth/logout', data: {
          "refresh_token": tokenToClear
        });
      } catch (_) {
        // Carry on—local state destruction must complete regardless of network packet status
      }
    }
    await forceLogout();
  }

  /// Immediate state wiping and encrypted storage clearance
  Future<void> forceLogout() async {
    _accessToken = null;
    _refreshToken = null;
    _currentUser = null;
    
    // Purges strings entirely from device hardware keyspace registers
    await _secureStorage.delete(key: 'access_token');
    await _secureStorage.delete(key: 'refresh_token');
    
    notifyListeners();
  }

  /// Direct parallel streaming pipeline setting values on local memory fields and encrypted key blocks
  Future<void> _persistTokensAndUser(Map<String, dynamic> data) async {
    _accessToken = data['access_token'];
    _refreshToken = data['refresh_token'];
    _currentUser = data['user'];

    // Save tokens securely to the encrypted device storage
    await _secureStorage.write(key: 'access_token', value: _accessToken);
    await _secureStorage.write(key: 'refresh_token', value: _refreshToken);
  }
}