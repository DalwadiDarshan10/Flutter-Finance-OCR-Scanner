import 'package:equatable/equatable.dart';
import '../../domain/entities/card_details.dart';
import '../../domain/entities/bank_details.dart';

abstract class ScannerState extends Equatable {
  const ScannerState();
  
  @override
  List<Object?> get props => [];
}

class ScannerInitial extends ScannerState {}

class ScannerLoading extends ScannerState {
  final String message;
  const ScannerLoading({this.message = 'Processing Image...'});
  
  @override
  List<Object?> get props => [message];
}

class ScannerCardSuccess extends ScannerState {
  final CardDetails cardDetails;
  const ScannerCardSuccess(this.cardDetails);
  
  @override
  List<Object?> get props => [cardDetails];
}

class ScannerPassbookSuccess extends ScannerState {
  final BankDetails bankDetails;
  const ScannerPassbookSuccess(this.bankDetails);
  
  @override
  List<Object?> get props => [bankDetails];
}

class ScannerFailure extends ScannerState {
  final String error;
  const ScannerFailure(this.error);
  
  @override
  List<Object?> get props => [error];
}
