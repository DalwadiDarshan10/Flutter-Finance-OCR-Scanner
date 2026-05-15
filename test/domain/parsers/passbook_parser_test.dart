import 'package:flutter_test/flutter_test.dart';
import 'package:solulab_assignment/features/scanner/domain/parsers/passbook_parser.dart';

void main() {
  group('PassbookParser', () {
    test('extracts passbook details correctly', () {
      final text = "STATE BANK\nA/C 123456789012\nIFSC SBIN0001234\nNAME MR JOHN DOE\nBALANCE 5000";
      final result = PassbookParser.parsePassbook(text);
      
      expect(result.accountNumber.value, "123456789012");
      expect(result.ifscCode.value, "SBIN0001234");
      expect(result.accountHolderName.value, "JOHN DOE");
    });
  });
}
