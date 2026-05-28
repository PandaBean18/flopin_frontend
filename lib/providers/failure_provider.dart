import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/failure_post.dart';

class FailureProvider extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:3000/api/v1', 
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
    headers: {'Content-Type': 'application/json'},
  ));

  List<FailurePost> _feedPosts = [];
  bool _isLoading = false;

  List<FailurePost> get feedPosts => _feedPosts;
  bool get isLoading => _isLoading;

  Future<void> fetchFeed() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _dio.get('/posts');
      if (response.statusCode == 200) {
        List<dynamic> rawList = response.data;
        _feedPosts = rawList.map((json) => FailurePost.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      debugPrint('[API DISPATCH OUTAGE] GET /posts failed: ${e.message}');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createFailure({
    required String userId,
    required String category,
    required String story,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        "post": {
          "user_id": userId,
          "category": category,
          "story": story
        }
      };

      final response = await _dio.post('/posts', data: payload);

      if (response.statusCode == 201) {
        final newPost = FailurePost.fromJson(response.data);
        
        _feedPosts.insert(0, newPost);
        notifyListeners();
        return true;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        debugPrint('[VALIDATION FAILURE] Validation errors: ${e.response?.data["errors"]}');
      }
      debugPrint('[API DISPATCH OUTAGE] POST /posts failure: $e');
    }
    return false;
  }

  Future<void> submitReaction({
    required String postId,
    required String userId,
    required String reactionType,
  }) async {
    try {
      final Map<String, dynamic> payload = {
        "reaction": {
          "user_id": userId,
          "reaction_type": reactionType
        }
      };

      await _dio.post('/posts/$postId/reactions', data: payload);

    } on DioException catch (e) {
      debugPrint('[API REACTION ERROR] Already reacted or validation failed: $e');
    }
  }
}