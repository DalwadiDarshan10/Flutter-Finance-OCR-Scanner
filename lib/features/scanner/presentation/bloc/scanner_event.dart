import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../../../core/utils/image_preprocessor.dart';

abstract class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object> get props => [];
}

class ScanDocumentEvent extends ScannerEvent {
  final File imageFile;
  final DocumentType type;

  const ScanDocumentEvent(this.imageFile, this.type);

  @override
  List<Object> get props => [imageFile, type];
}

class ResetScannerEvent extends ScannerEvent {}
