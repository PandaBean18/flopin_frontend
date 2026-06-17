import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'api_client.dart';

class MediaService {
  final ApiClient _apiClient;
  MediaService(this._apiClient);
  Future<Map<String, dynamic>?> uploadSticker({
    required File imageFile,
    required String stickerName,
    required String userId,
  }) async {

    try {
      debugPrint('[MEDIA CORE] Initializing secure signature handshake with Rails API...');
      final signatureResponse = await _apiClient.dio.get('/stickers/signature');
      
      if (signatureResponse.statusCode != 200) {
        throw Exception('Server denied credentials acquisition sequence.');
      }

      final Map<String, dynamic> signatureData = signatureResponse.data;
      final String signature = signatureData['signature'];
      final int timestamp = signatureData['timestamp'];
      final String apiKey = signatureData['api_key'];
      final String cloudName = signatureData['cloud_name'];
      final String folder = signatureData['folder'];

      debugPrint('[MEDIA CORE] Payload signature verified. Streaming raw bytes directly to Cloudinary...');
      
      final String fileName = imageFile.path.split('/').last;
      
      final FormData cloudinaryPayload = FormData.fromMap({
        'file': await MultipartFile.fromFile(imageFile.path, filename: fileName),
        'api_key': apiKey,
        'timestamp': timestamp,
        'signature': signature,
        'folder': folder,
      });

      final Dio cloudinaryClient = Dio();
      final String cloudinaryUrl = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

      final cloudinaryResponse = await cloudinaryClient.post(
        cloudinaryUrl,
        data: cloudinaryPayload,
      );

      if (cloudinaryResponse.statusCode != 200) {
        throw Exception('Cloudinary binary byte ingestion pipeline rejected data stream.');
      }

      final String cloudinaryPublicId = cloudinaryResponse.data['public_id'];
      debugPrint('[MEDIA CORE] Cloudinary ingestion complete. Public ID generated: $cloudinaryPublicId');

      debugPrint('[MEDIA CORE] Mapping generated asset back to decoupling media engine database arrays...');
      
      final Map<String, dynamic> railsRegistrationPayload = {
        "sticker": {
          "user_id": userId,
          "name": stickerName.trim().toLowerCase().replaceAll(' ', '_'),
          "cloudinary_public_id": cloudinaryPublicId
        }
      };

      final registrationResponse = await _apiClient.dio.post(
        '/stickers',
        data: railsRegistrationPayload,
      );

      if (registrationResponse.statusCode == 201) {
        debugPrint('[MEDIA CORE] System asset pipeline completely synchronized.');
        return registrationResponse.data; // Returns sticker_id, name, url, creator_id
      }

    } on DioException catch (e) {
      print(e);
      debugPrint('[MEDIA DISASTER] Network asset transport aborted: ${e.response?.data ?? e.message}');
    } catch (e) {
      debugPrint('[MEDIA DISASTER] Local runtime processing error: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> uploadAvatar({
    required File imageFile,
    required String userId
  }) async {

    try {
      debugPrint('[MEDIA CORE] Initializing secure avatar signature handshake with Rails API...');
      
      final signatureResponse = await _apiClient.dio.get(
        '/media/signature',
        queryParameters: {'type': 'profile_picture'},
      );
      
      if (signatureResponse.statusCode != 200) {
        throw Exception('Server denied credentials acquisition sequence.');
      }

      final Map<String, dynamic> signatureData = signatureResponse.data;
      final String signature = signatureData['signature'];
      final int timestamp = signatureData['timestamp'];
      final String apiKey = signatureData['api_key'];
      final String cloudName = signatureData['cloud_name'];
      final String folder = signatureData['folder'];

      debugPrint('[MEDIA CORE] Avatar signature verified. Streaming raw bytes directly to Cloudinary...');
      
      final String fileName = imageFile.path.split('/').last;
      
      final FormData cloudinaryPayload = FormData.fromMap({
        'file': await MultipartFile.fromFile(imageFile.path, filename: fileName),
        'api_key': apiKey,
        'timestamp': timestamp,
        'signature': signature,
        'folder': folder,
      });

      final Dio cloudinaryClient = Dio();
      final String cloudinaryUrl = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

      final cloudinaryResponse = await cloudinaryClient.post(
        cloudinaryUrl,
        data: cloudinaryPayload,
      );

      if (cloudinaryResponse.statusCode != 200) {
        throw Exception('Cloudinary binary byte ingestion pipeline rejected data stream.');
      }

      final String cloudinaryPublicId = cloudinaryResponse.data['public_id'];
      debugPrint('[MEDIA CORE] Cloudinary avatar ingestion complete. Public ID generated: $cloudinaryPublicId');

      debugPrint('[MEDIA CORE] Mapping generated avatar public ID back to user record...');
      
      final Map<String, dynamic> userPatchPayload = {
        "user": {
          "cloudinary_public_id": cloudinaryPublicId
        }
      };

      final patchResponse = await _apiClient.dio.patch(
        '/users/$userId',
        data: userPatchPayload,
      );

      if (patchResponse.statusCode == 200) {
        debugPrint('[MEDIA CORE] User avatar pipeline completely synchronized.');
        return patchResponse.data;
      }

    } on DioException catch (e) {
      debugPrint('[MEDIA DISASTER] Network avatar transport aborted: ${e.response?.data ?? e.message}');
    } catch (e) {
      debugPrint('[MEDIA DISASTER] Local runtime processing error: $e');
    }
    return null;
  }
}