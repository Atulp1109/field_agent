import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/visit.dart';

class VisitFormState {
  const VisitFormState({this.outcome = VisitOutcome.sale});
  final VisitOutcome outcome;
}

class VisitFormCubit extends Cubit<VisitFormState> {
  VisitFormCubit() : super(const VisitFormState());

  void selectOutcome(VisitOutcome outcome) {
    emit(VisitFormState(outcome: outcome));
  }
}
