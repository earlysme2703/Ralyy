import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../config/supabase_config.dart';
import '../config/constants.dart';
import '../utils/image_helper.dart';

class StorageService {
  static const _uuid = Uuid();

  /// Upload image to Supabase Storage
  /// Returns: {url: String, path: String}
  static Future<Map<String, String>> uploadImage({
    required File imageFile,
    required String userId,
  }) async {
    try {
      // Check file size
      final isValid = await ImageHelper.isFileSizeValid(imageFile);
      if (!isValid) {
        throw Exception('File size exceeds ${AppConstants.maxImageSizeBytes / (1024 * 1024)} MB');
      }

      // Compress image
      final compressedBytes = await ImageHelper.compressImage(imageFile);

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueId = _uuid.v4().substring(0, 8);
      final fileName = '${timestamp}_$uniqueId.jpg';

      // Create path: userId/filename
      final filePath = '$userId/$fileName';

      if (kDebugMode) {
        print('📤 Uploading image to: $filePath');
      }

      // Upload to Supabase Storage
      final uploadPath = await SupabaseConfig.storage
          .from(AppConstants.storageBucket)
          .uploadBinary(
            filePath,
            compressedBytes,
          );

      // Get public URL
      final publicUrl = SupabaseConfig.storage
          .from(AppConstants.storageBucket)
          .getPublicUrl(filePath);

      if (kDebugMode) {
        print('✅ Image uploaded successfully');
        print('   URL: $publicUrl');
      }

      return {
        'url': publicUrl,
        'path': filePath,
      };
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error uploading image: $e');
      }
      rethrow;
    }
  }

  /// Delete image from Supabase Storage
  static Future<void> deleteImage(String imagePath) async {
    try {
      if (kDebugMode) {
        print('🗑️ Deleting image: $imagePath');
      }

      await SupabaseConfig.storage
          .from(AppConstants.storageBucket)
          .remove([imagePath]);

      if (kDebugMode) {
        print('✅ Image deleted successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting image: $e');
      }
      rethrow;
    }
  }

  /// Delete multiple images
  static Future<void> deleteImages(List<String> imagePaths) async {
    try {
      if (imagePaths.isEmpty) return;

      if (kDebugMode) {
        print('🗑️ Deleting ${imagePaths.length} images');
      }

      await SupabaseConfig.storage
          .from(AppConstants.storageBucket)
          .remove(imagePaths);

      if (kDebugMode) {
        print('✅ ${imagePaths.length} images deleted successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting images: $e');
      }
      rethrow;
    }
  }

  /// Get image URL from path
  static String getImageUrl(String imagePath) {
    return SupabaseConfig.storage
        .from(AppConstants.storageBucket)
        .getPublicUrl(imagePath);
  }

  /// Check if image exists
  static Future<bool> imageExists(String imagePath) async {
    try {
      final files = await SupabaseConfig.storage
          .from(AppConstants.storageBucket)
          .list(path: imagePath.split('/').first);

      final fileName = imagePath.split('/').last;
      return files.any((file) => file.name == fileName);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error checking image existence: $e');
      }
      return false;
    }
  }
}