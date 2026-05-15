import 'package:equatable/equatable.dart';
import 'parsed_field.dart';

class CardDetails extends Equatable {
  final ParsedField<String> cardNumber;
  final ParsedField<String> expiryDate;
  final ParsedField<String> cardHolderName;

  const CardDetails({
    required this.cardNumber,
    required this.expiryDate,
    required this.cardHolderName,
  });

  String get maskedCardNumber {
    if (cardNumber.value == null) return "XXXX XXXX XXXX XXXX";
    final clean = cardNumber.value!.replaceAll(RegExp(r'\s+|-'), '');
    if (clean.length < 4) return clean;
    return 'XXXX XXXX XXXX ${clean.substring(clean.length - 4)}';
  }

  @override
  List<Object?> get props => [cardNumber, expiryDate, cardHolderName];
}
