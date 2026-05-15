import 'dart:io';
import '../../../../core/utils/image_preprocessor.dart';
import '../../domain/entities/card_details.dart';
import '../../domain/entities/bank_details.dart';
import '../../domain/parsers/card_parser.dart';
import '../../domain/parsers/passbook_parser.dart';
import '../services/mlkit_ocr_service.dart';

class ScannerRepositoryImpl {
  final ImagePreprocessor _preprocessor;
  final MLKitOcrService _ocrService;

  ScannerRepositoryImpl({
    required ImagePreprocessor preprocessor,
    required MLKitOcrService ocrService,
  })  : _preprocessor = preprocessor,
        _ocrService = ocrService;

  Future<CardDetails> scanCard(File imageFile) async {
    // 1. Preprocess
    final processedFile = await _preprocessor.processImage(imageFile, DocumentType.card);
    if (processedFile == null) {
      throw Exception('Image processing failed');
    }

    // 2. OCR Extraction
    final rawText = await _ocrService.extractText(processedFile);
    if (rawText.isEmpty) {
      throw Exception('No text detected in image');
    }

    // 3. Cleanup processed image
    if (processedFile.path != imageFile.path) {
      try {
        await processedFile.delete();
      } catch (_) {}
    }

    // 4. Parsing
    return CardParser.parseCard(rawText);
  }

  Future<BankDetails> scanPassbook(File imageFile) async {
    // 1. Preprocess
    final processedFile = await _preprocessor.processImage(imageFile, DocumentType.passbook);
    if (processedFile == null) {
      throw Exception('Image processing failed');
    }

    // 2. OCR Extraction
    final rawText = await _ocrService.extractText(processedFile);
    if (rawText.isEmpty) {
      throw Exception('No text detected in image');
    }

    // 3. Cleanup processed image
    if (processedFile.path != imageFile.path) {
      try {
        await processedFile.delete();
      } catch (_) {}
    }

    // 4. Parsing
    return PassbookParser.parsePassbook(rawText);
  }
}
