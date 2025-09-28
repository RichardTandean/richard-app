import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../app/env/env.dart';

class ImageService {
  static Future<File?> compressImage(File imageFile) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath = path.join(
        tempDir.path,
        '${DateTime.now().millisecondsSinceEpoch}_compressed.jpg',
      );

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        targetPath,
        quality: Env.imageQuality,
        minWidth: 300,
        minHeight: 300,
      );

      if (compressedFile != null) {
        return File(compressedFile.path);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> isImageSizeValid(File imageFile) async {
    try {
      final fileSize = await imageFile.length();
      const maxSize = 5 * 1024 * 1024; // 5MB
      return fileSize <= maxSize;
    } catch (e) {
      return false;
    }
  }

  static Future<File?> compressImageIfNeeded(File imageFile) async {
    try {
      // Check if image needs compression
      final isValidSize = await isImageSizeValid(imageFile);
      if (isValidSize) {
        return imageFile;
      }

      // Compress the image
      return await compressImage(imageFile);
    } catch (e) {
      return null;
    }
  }
}
