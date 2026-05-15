import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';

enum DocumentType { card, passbook }

class ImagePreprocessor {
  Future<File?> processImage(File inputImage, DocumentType type) async {
    return compute(_processImageSync, {'file': inputImage, 'type': type});
  }

  static File? _processImageSync(Map<String, dynamic> params) {
    File file = params['file'];
    DocumentType type = params['type'];

    final imageBytes = file.readAsBytesSync();
    img.Image? decodedImage = img.decodeImage(imageBytes);

    if (decodedImage == null) return null;

    img.Image processed = decodedImage;
    
    // Auto-rotate image based on EXIF
    processed = img.bakeOrientation(processed);

    // Resize intelligently to balance speed and quality
    if (processed.width > 1600 || processed.height > 1600) {
      processed = img.copyResize(processed, 
        width: processed.width > processed.height ? 1600 : 0, 
        height: processed.height > processed.width ? 1600 : 0);
    }
    
    // Convert grayscale
    processed = img.grayscale(processed);

    if (type == DocumentType.card) {
      // Dynamic contrast for cards
      processed = img.adjustColor(processed, contrast: 1.6, brightness: 1.1);
      // Aggressive sharpen for embossed text
      processed = img.convolution(processed, filter: [
        0, -1, 0,
        -1, 5, -1,
        0, -1, 0
      ]);
    } else {
      // Passbook preprocessing: High contrast, remove shadows
      processed = img.adjustColor(processed, contrast: 1.4, brightness: 1.2);
      // Stronger matrix to eliminate background noise/stamps
      processed = img.convolution(processed, filter: [
        -1, -1, -1,
        -1,  9, -1,
        -1, -1, -1
      ]);
    }

    final outputBytes = img.encodeJpg(processed, quality: 95);
    final processedFile = File('${file.parent.path}/processed_${DateTime.now().millisecondsSinceEpoch}.jpg');
    processedFile.writeAsBytesSync(outputBytes);
    return processedFile;
  }
}
