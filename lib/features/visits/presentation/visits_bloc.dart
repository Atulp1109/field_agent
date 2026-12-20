import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/visit.dart';
import '../domain/use_cases/visit_use_cases.dart';

sealed class VisitsEvent {
  const VisitsEvent();
}

final class VisitsStarted extends VisitsEvent {
  const VisitsStarted();
}

final class VisitAdded extends VisitsEvent {
  const VisitAdded({
    required this.shopName,
    required this.outcome,
    required this.note,
    this.photoPath,
  });

  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final String? photoPath;
}

final class VisitUpdated extends VisitsEvent {
  const VisitUpdated({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.photoPath,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final String? photoPath;
}

final class VisitDeleted extends VisitsEvent {
  const VisitDeleted(this.id);
  final String id;
}

final class RetryVisitsSync extends VisitsEvent {
  const RetryVisitsSync();
}

class VisitsState {
  const VisitsState({
    this.visits = const [],
    this.loading = true,
    this.saving = false,
    this.error,
  });

  final List<Visit> visits;
  final bool loading;
  final bool saving;
  final String? error;

  List<Visit> get todayVisits {
    final now = DateTime.now();
    return visits
        .where((visit) =>
            visit.visitedAt.year == now.year &&
            visit.visitedAt.month == now.month &&
            visit.visitedAt.day == now.day)
        .toList();
  }

  VisitsState copyWith({
    List<Visit>? visits,
    bool? loading,
    bool? saving,
    String? error,
    bool clearError = false,
  }) =>
      VisitsState(
        visits: visits ?? this.visits,
        loading: loading ?? this.loading,
        saving: saving ?? this.saving,
        error: clearError ? null : error ?? this.error,
      );
}

class VisitsBloc extends Bloc<VisitsEvent, VisitsState> {
  VisitsBloc({
    required GetVisits getVisits,
    required SaveVisit saveVisit,
    required UpdateVisit updateVisit,
    required DeleteVisit deleteVisit,
    required SyncVisit syncVisit,
  })  : _getVisits = getVisits,
        _saveVisit = saveVisit,
        _updateVisit = updateVisit,
        _deleteVisit = deleteVisit,
        _syncVisitUseCase = syncVisit,
        super(const VisitsState()) {
    on<VisitsEvent>(_handleEvent, transformer: sequential());
    add(const VisitsStarted());
    _retryTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => add(const RetryVisitsSync()),
    );
  }

  final GetVisits _getVisits;
  final SaveVisit _saveVisit;
  final UpdateVisit _updateVisit;
  final DeleteVisit _deleteVisit;
  final SyncVisit _syncVisitUseCase;
  late final Timer _retryTimer;

  Future<void> _handleEvent(
    VisitsEvent event,
    Emitter<VisitsState> emit,
  ) async {
    try {
      switch (event) {
        case VisitsStarted():
          final visits = await _getVisits();
          emit(state.copyWith(visits: visits, loading: false, clearError: true));
          await _syncUnsent(emit);
        case VisitAdded():
          emit(state.copyWith(saving: true, clearError: true));
          final visit = Visit(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            shopName: event.shopName.trim(),
            outcome: event.outcome,
            note: event.note.trim(),
            visitedAt: DateTime.now(),
            photoPath: event.photoPath,
          );
          await _saveVisit(visit);
          emit(state.copyWith(visits: [visit, ...state.visits]));
          await _syncVisit(visit, emit);
          emit(state.copyWith(saving: false));
        case VisitUpdated():
          emit(state.copyWith(saving: true, clearError: true));
          final original =
              state.visits.firstWhere((visit) => visit.id == event.id);
          final updated = original.copyWith(
            shopName: event.shopName.trim(),
            outcome: event.outcome,
            note: event.note.trim(),
            photoPath: event.photoPath,
            clearPhoto: event.photoPath == null,
            syncStatus: SyncStatus.pending,
          );
          await _updateVisit(updated);
          emit(state.copyWith(
            visits: state.visits
                .map((visit) => visit.id == updated.id ? updated : visit)
                .toList(),
          ));
          await _syncVisit(updated, emit);
          emit(state.copyWith(saving: false));
        case VisitDeleted():
          emit(state.copyWith(saving: true, clearError: true));
          await _deleteVisit(event.id);
          emit(state.copyWith(
            visits: state.visits.where((visit) => visit.id != event.id).toList(),
            saving: false,
          ));
        case RetryVisitsSync():
          await _syncUnsent(emit);
      }
    } catch (error) {
      emit(state.copyWith(
        loading: false,
        saving: false,
        error: 'Could not save or load visits. Your saved visits remain on this phone.',
      ));
    }
  }

  Future<void> _syncUnsent(Emitter<VisitsState> emit) async {
    for (final visit in List<Visit>.of(state.visits)) {
      if (visit.syncStatus != SyncStatus.synced) {
        await _syncVisit(visit, emit);
      }
    }
  }

  Future<void> _syncVisit(Visit visit, Emitter<VisitsState> emit) async {
    await _syncVisitUseCase(visit);
    final visits = await _getVisits();
    emit(state.copyWith(visits: visits));
  }

  @override
  Future<void> close() {
    _retryTimer.cancel();
    return super.close();
  }
}
