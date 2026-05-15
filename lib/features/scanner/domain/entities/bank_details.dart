import 'package:equatable/equatable.dart';
import 'parsed_field.dart';

class BankDetails extends Equatable {
  final ParsedField<String> accountHolderName;
  final ParsedField<String> accountNumber;
  final ParsedField<String> ifscCode;

  const BankDetails({
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
  });

  @override
  List<Object?> get props => [accountHolderName, accountNumber, ifscCode];
}
