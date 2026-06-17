import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../providers/auth_provider.dart';

class ApiClient {
  final Dio dio = Dio(BaseOptions(
    baseUrl: 'http://localhost:3000/api/v1',
    connectTimeout: const Duration(seconds: 10),
  ));

  final AuthProvider authProvider;

  ApiClient(this.authProvider) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = authProvider.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },

        onError: (DioException error, handler) async {
          final bool isUnauthorized = error.response?.statusCode == 401;
          final bool isTokenExpired = error.response?.data?['code'] == 'TOKEN_EXPIRED';

          if (isUnauthorized && isTokenExpired) {
            debugPrint('[INTERCEPTOR EVENT] Detected expired access token. Locking downstream lanes...');
            
            // Execute the token rotation routine 
            final bool success = await authProvider.rotateSessionTokens();

            if (success) {
              debugPrint('[INTERCEPTOR EVENT] Token rotated successfully. Re-dispatching failed request...');
              
              final RequestOptions originalOptions = error.requestOptions;
              originalOptions.headers['Authorization'] = 'Bearer ${authProvider.accessToken}';

              try {
                final response = await Dio().fetch(originalOptions);
                return handler.resolve(response);
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }

          return handler.next(error);
        },
      ),
    );
  }
}