import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/image_preprocessor.dart';
import '../../data/repositories/scanner_repository_impl.dart';
import 'scanner_event.dart';
import 'scanner_state.dart';

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  final ScannerRepositoryImpl _repository;

  ScannerBloc({required ScannerRepositoryImpl repository})
      : _repository = repository,
        super(ScannerInitial()) {
    on<ScanDocumentEvent>(_onScanDocument);
    on<ResetScannerEvent>((event, emit) => emit(ScannerInitial()));
  }

  Future<void> _onScanDocument(
    ScanDocumentEvent event,
    Emitter<ScannerState> emit,
  ) async {
    emit(ScannerLoading(message: 'Analyzing ${event.type == DocumentType.card ? "Card" : "Passbook"}...'));
    try {
      if (event.type == DocumentType.card) {
        final result = await _repository.scanCard(event.imageFile);
        emit(ScannerCardSuccess(result));
      } else {
        final result = await _repository.scanPassbook(event.imageFile);
        emit(ScannerPassbookSuccess(result));
      }
    } catch (e) {
      emit(ScannerFailure(e.toString()));
    }
  }
}
