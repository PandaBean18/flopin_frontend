import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class MediaService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://10.0.2.2:3000/api/v1', 
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
  ));

  Future<Map<String, dynamic>?> uploadSticker({
    required File imageFile,
    required String stickerName,
  }) async {
    const String activeUserId = "3a1f5f9e-dcf8-4c88-8e39-9c06e3719574";

    try {
      debugPrint('[MEDIA CORE] Initializing secure signature handshake with Rails API...');
      final signatureResponse = await _dio.get('/stickers/signature');
      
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
          "user_id": activeUserId,
          "name": stickerName.trim().toLowerCase().replaceAll(' ', '_'),
          "cloudinary_public_id": cloudinaryPublicId
        }
      };

      final registrationResponse = await _dio.post(
        '/stickers',
        data: railsRegistrationPayload,
      );

      if (registrationResponse.statusCode == 201) {
        debugPrint('[MEDIA CORE] System asset pipeline completely synchronized.');
        return registrationResponse.data; // Returns sticker_id, name, url, creator_id
      }

    } on DioException catch (e) {
      debugPrint('[MEDIA DISASTER] Network asset transport aborted: ${e.response?.data ?? e.message}');
    } catch (e) {
      debugPrint('[MEDIA DISASTER] Local runtime processing error: $e');
    }
    return null;
  }
}