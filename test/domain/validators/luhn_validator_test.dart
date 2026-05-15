import 'package:flutter_test/flutter_test.dart';
import 'package:solulab_assignment/features/scanner/domain/validators/luhn_validator.dart';

void main() {
  group('LuhnValidator', () {
    test('returns true for known valid card number', () {
      // Visa test card
      expect(LuhnValidator.isValidCard('4222222222222'), true);
      expect(LuhnValidator.isValidCard('4222 2222 2222 2'), true);
      expect(LuhnValidator.isValidCard('4222-2222-2222-2'), true);
    });

    test('returns false for invalid card number', () {
      expect(LuhnValidator.isValidCard('4222222222223'), false);
    });
    
    test('returns false for string length less than 13 or greater than 19', () {
      expect(LuhnValidator.isValidCard('422222222222'), false); // length 12
      expect(LuhnValidator.isValidCard('42222222222222222222'), false); // length 20
    });
  });
}
