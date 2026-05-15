import '../entities/bank_details.dart';
import '../entities/parsed_field.dart';

class PassbookParser {
  static BankDetails parsePassbook(String rawText) {
    final processedText = _normalizeOCRText(rawText);

    final lines = processedText
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final nameResult = _extractName(lines);
    final accountResult = _extractAccountNumber(lines);
    final ifscResult = _extractIFSC(lines);

    return BankDetails(
      accountHolderName: ParsedField(
        value: nameResult['value'] as String?,
        confidence: nameResult['confidence'] as double,
      ),
      accountNumber: ParsedField(
        value: accountResult['value'] as String?,
        confidence: accountResult['confidence'] as double,
      ),
      ifscCode: ParsedField(
        value: ifscResult['value'] as String?,
        confidence: ifscResult['confidence'] as double,
      ),
    );
  }

  static String _normalizeOCRText(String text) {
    return text
        .replaceAll('|', '1')
        .replaceAll('¦', '1')
        .replaceAll('—', '-')
        .replaceAll('SBINO', 'SBIN0')
        .replaceAll('SBIINO', 'SBIN0')
        .replaceAll('SBIIN', 'SBIN')
        .replaceAll('SBI1', 'SBIN')
        .replaceAll(RegExp(r'\t'), ' ')
        .replaceAll(RegExp(r' {2,}'), ' ')
        .replaceAll(RegExp(r'[^\x00-\x7F]'), ' ')
        .trim();
  }

  static Map<String, dynamic> _extractIFSC(List<String> lines) {
    final labels = [
      'IFSC',
      'IFS CODE',
      'IFSC CODE',
    ];

    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].toUpperCase();

      bool hasLabel = false;

      for (final label in labels) {
        if (line.contains(label)) {
          hasLabel = true;
          break;
        }
      }

      if (!hasLabel) continue;

      final nearbyLines = [
        line,
        if (i + 1 < lines.length) lines[i + 1].toUpperCase(),
        if (i + 2 < lines.length) lines[i + 2].toUpperCase(),
      ];

      for (String nearby in nearbyLines) {
        nearby = nearby
            .replaceAll(' ', '')
            .replaceAll('O', '0')
            .replaceAll('SBI1', 'SBIN')
            .replaceAll('SBIIN', 'SBIN')
            .replaceAll('SBINO', 'SBIN0');

        final match = RegExp(
          r'[A-Z]{4}0[A-Z0-9]{6}',
        ).firstMatch(nearby);

        if (match != null) {
          return {
            'value': match.group(0),
            'confidence': 0.99,
          };
        }
      }
    }

    return {
      'value': null,
      'confidence': 0.0,
    };
  }

  static Map<String, dynamic> _extractName(List<String> lines) {
    final labels = [
      'NAME',
      'CUSTOMER NAME',
      'ACCOUNT HOLDER',
      'A/C NAME',
    ];

    final invalidWords = [
      'ROAD',
      'STREET',
      'AREA',
      'TOWER',
      'NEAR',
      'DIST',
      'STATE',
      'INDIA',
      'PHONE',
      'EMAIL',
      'IFSC',
      'MICR',
      'ACCOUNT',
      'CIF',
      'BRANCH',
      'BANK',
    ];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();

      bool hasLabel = false;

      for (final label in labels) {
        if (line.contains(label)) {
          hasLabel = true;
          break;
        }
      }

      if (!hasLabel) continue;

      final nearbyLines = [
        line,
        if (i + 1 < lines.length) lines[i + 1].toUpperCase(),
        if (i + 2 < lines.length) lines[i + 2].toUpperCase(),
      ];

      for (String candidate in nearbyLines) {
        candidate = candidate
            .replaceAll('CUSTOMER NAME', '')
            .replaceAll('ACCOUNT HOLDER', '')
            .replaceAll('A/C NAME', '')
            .replaceAll('NAME', '')
            .replaceAll(RegExp(r'\bMR\b\.?'), '')
            .replaceAll(RegExp(r'\bMRS\b\.?'), '')
            .replaceAll(RegExp(r'\bMS\b\.?'), '')
            .replaceAll(RegExp(r'\bDR\b\.?'), '')
            .replaceAll(RegExp(r'\bSHRI\b\.?'), '')
            .replaceAll(RegExp(r'[^A-Z\s]'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

        if (candidate.length < 5) {
          continue;
        }

        if (RegExp(r'\d').hasMatch(candidate)) {
          continue;
        }

        bool invalid = false;

        for (final word in invalidWords) {
          if (candidate.contains(word)) {
            invalid = true;
            break;
          }
        }

        if (invalid) continue;

        final words = candidate
            .split(' ')
            .where((e) => e.isNotEmpty)
            .toList();

        if (words.length < 2 || words.length > 4) {
          continue;
        }

        return {
          'value': candidate,
          'confidence': 0.99,
        };
      }
    }

    return {
      'value': null,
      'confidence': 0.0,
    };
  }

  static Map<String, dynamic> _extractAccountNumber(List<String> lines) {
    final labels = [
      'ACCOUNT NO',
      'ACCOUNT NUMBER',
      'ACCOUNT',
      'A/C',
      'ACC NO',
    ];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].toUpperCase();

      bool hasLabel = false;

      for (final label in labels) {
        if (line.contains(label)) {
          hasLabel = true;
          break;
        }
      }

      if (!hasLabel) continue;

      final nearbyLines = [
        line,
        if (i + 1 < lines.length) lines[i + 1].toUpperCase(),
      ];

      for (final nearby in nearbyLines) {
        final matches = RegExp(r'\d{9,18}').allMatches(nearby);

        for (final match in matches) {
          final number = match.group(0)!;

          if (number.length == 10) {
            continue;
          }

          final luhnValid = _passesLuhn(number);

          return {
            'value': number,
            'confidence': luhnValid ? 0.99 : 0.90,
          };
        }
      }
    }

    return {
      'value': null,
      'confidence': 0.0,
    };
  }

  static bool _passesLuhn(String number) {
    int sum = 0;
    bool alternate = false;

    for (int i = number.length - 1; i >= 0; i--) {
      int n = int.parse(number[i]);

      if (alternate) {
        n *= 2;
        if (n > 9) {
          n -= 9;
        }
      }

      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }
}
