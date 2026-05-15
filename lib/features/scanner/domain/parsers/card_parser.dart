import '../../../../core/constants/regex_patterns.dart';
import '../../../../core/utils/text_cleaner.dart';
import '../entities/card_details.dart';
import '../entities/parsed_field.dart';
import '../validators/luhn_validator.dart';

class CardParser {
  static CardDetails parseCard(String rawText) {
    final lines = rawText.split('\n');
    
    String? cardNumber;
    double cardConfidence = 0.0;
    
    String? expiryDate;
    double expiryConfidence = 0.0;
    
    String? cardHolderName;
    double nameConfidence = 0.0;

    for (var line in lines) {
      final cleanedLine = TextCleaner.normalizeLine(line);
      final contextCleanedLine = TextCleaner.contextAwareClean(cleanedLine);

      // Card Number parsing
      if (cardNumber == null) {
        final match = RegExp(RegexPatterns.cardNumber).firstMatch(contextCleanedLine);
        if (match != null) {
          final potentialNumber = match.group(0)!;
          if (LuhnValidator.isValidCard(potentialNumber)) {
            cardNumber = potentialNumber;
            cardConfidence = 1.0; // Excellent confidence with Luhn
          } else {
             // We found a regex match but it failed Luhn. Might be partial scan.
             if (potentialNumber.replaceAll(RegExp(r'\D'), '').length >= 13) {
                 cardNumber = potentialNumber;
                 cardConfidence = 0.4; // Low confidence, failed validation
             }
          }
        }
      }

      // Expiry Date parsing
      if (expiryDate == null) {
        final match = RegExp(RegexPatterns.expiryDate).firstMatch(contextCleanedLine);
        if (match != null) {
          expiryDate = match.group(0);
          expiryConfidence = 0.95; // High confidence for date format match
        }
      }
      
      // Name parsing (very heuristic based)
      if (cardHolderName == null && cardNumber != null && expiryDate != null) {
        if (!_isInvalidNameLine(cleanedLine)) {
            if (cardHolderName == null || cleanedLine.length > cardHolderName.length) {
               if(cleanedLine.length > 5 && cleanedLine.toUpperCase() == cleanedLine) {
                 cardHolderName = cleanedLine;
                 nameConfidence = 0.85; // Good confidence if after number/expiry
               }
            }
        }
      }
    }

    if (cardHolderName == null) {
        for(var line in lines) {
             final cleanedLine = TextCleaner.normalizeLine(line);
             if (!_isInvalidNameLine(cleanedLine) && cleanedLine.toUpperCase() == cleanedLine && cleanedLine.length > 5) {
                 cardHolderName = cleanedLine;
                 nameConfidence = 0.60; // Medium confidence, heuristic guess
                 break;
             }
        }
    }

    return CardDetails(
      cardNumber: ParsedField(value: cardNumber, confidence: cardConfidence),
      expiryDate: ParsedField(value: expiryDate, confidence: expiryConfidence),
      cardHolderName: ParsedField(value: cardHolderName, confidence: nameConfidence),
    );
  }
  
  static bool _isInvalidNameLine(String line) {
    final upperLine = line.toUpperCase();
    if (RegExp(r'\d').hasMatch(line)) return true;
    
    final invalidKeywords = [
      'VALID', 'THRU', 'EXPIRES', 'MONTH', 'YEAR', 
      'VISA', 'MASTERCARD', 'RUPAY', 'CREDIT', 'DEBIT', 
      'BANK', 'IFSC', 'CVV', 'INTERNATIONAL', 'DOMESTIC',
      'BUSINESS', 'CORPORATE', 'PLATINUM', 'GOLD', 'SIGNATURE'
    ];
    
    for (var keyword in invalidKeywords) {
      if (upperLine.contains(keyword)) return true;
    }
    
    return false;
  }
}
