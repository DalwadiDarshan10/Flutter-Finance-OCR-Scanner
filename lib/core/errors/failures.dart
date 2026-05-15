import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class OcrFailure extends Failure {
  const OcrFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
