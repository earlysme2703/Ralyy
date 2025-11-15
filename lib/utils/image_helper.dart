import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import '../config/constants.dart';

class ImageHelper {
  /// Compress and resize image
  static Future<Uint8List> compressImage(File imageFile) async {
    try {
      // Read image bytes
      final Uint8List imageBytes = await imageFile.readAsBytes();
      
      // Decode image
      img.Image? image = img.decodeImage(imageBytes);
      
      if (image == null) {
        throw Exception('Failed to decode image');
      }
      
      // Resize if width is larger than max width
      if (image.width > AppConstants.maxImageWidth) {
        image = img.copyResize(
          image,
          width: AppConstants.maxImageWidth,
        );
      }
      
      // Compress image
      final compressedBytes = img.encodeJpg(
        image,
        quality: AppConstants.imageQuality,
      );
      
      if (kDebugMode) {
        final originalSize = imageBytes.length / 1024; // KB
        final compressedSize = compressedBytes.length / 1024; // KB
        final reduction = ((originalSize - compressedSize) / originalSize * 100).toStringAsFixed(1);
        
        print('📸 Image compressed:');
        print('   Original: ${originalSize.toStringAsFixed(2)} KB');
        print('   Compressed: ${compressedSize.toStringAsFixed(2)} KB');
        print('   Reduction: $reduction%');
      }
      
      return Uint8List.fromList(compressedBytes);
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error compressing image: $e');
      }
      rethrow;
    }
  }
  
  /// Get file size in MB
  static Future<double> getFileSizeMB(File file) async {
    final bytes = await file.length();
    return bytes / (1024 * 1024);
  }
  
  /// Check if file size is valid
  static Future<bool> isFileSizeValid(File file) async {
    final bytes = await file.length();
    return bytes <= AppConstants.maxImageSizeBytes;
  }
  
  /// Get image dimensions
  static Future<Map<String, int>> getImageDimensions(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        return {'width': 0, 'height': 0};
      }
      
      return {
        'width': image.width,
        'height': image.height,
      };
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting image dimensions: $e');
      }
      return {'width': 0, 'height': 0};
    }
  }
}