import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/visit.dart';
import '../domain/use_cases/visit_use_cases.dart';

class VisitFormState {
  const VisitFormState({
    this.outcome = VisitOutcome.sale,
    this.photoPath,
    this.isCapturingPhoto = false,
    this.photoError,
  });

  final VisitOutcome outcome;
  final String? photoPath;
  final bool isCapturingPhoto;
  final String? photoError;
}

class VisitFormCubit extends Cubit<VisitFormState> {
  VisitFormCubit(
    this._capturePhoto, {
    VisitOutcome initialOutcome = VisitOutcome.sale,
    String? initialPhotoPath,
  }) : super(VisitFormState(
          outcome: initialOutcome,
          photoPath: initialPhotoPath,
        ));

  final CaptureShopFrontPhoto _capturePhoto;

  void selectOutcome(VisitOutcome outcome) {
    emit(VisitFormState(outcome: outcome, photoPath: state.photoPath));
  }

  Future<void> capturePhoto() async {
    emit(VisitFormState(
      outcome: state.outcome,
      photoPath: state.photoPath,
      isCapturingPhoto: true,
    ));
    try {
      final photoPath = await _capturePhoto();
      emit(VisitFormState(
        outcome: state.outcome,
        photoPath: photoPath ?? state.photoPath,
      ));
    } catch (_) {
      emit(VisitFormState(
        outcome: state.outcome,
        photoPath: state.photoPath,
        photoError: 'Could not take a photo. Please try again.',
      ));
    }
  }

  void removePhoto() {
    emit(VisitFormState(outcome: state.outcome));
  }
}
