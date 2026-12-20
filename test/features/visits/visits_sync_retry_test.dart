import 'package:flutter_test/flutter_test.dart';

import 'package:field_agent/features/visits/domain/entities/visit.dart';
import 'package:field_agent/features/visits/domain/repositories/visit_repository.dart';
import 'package:field_agent/features/visits/domain/use_cases/visit_use_cases.dart';
import 'package:field_agent/features/visits/presentation/visits_bloc.dart';

void main() {
  test('failed visit sync is retried and becomes synced', () async {
    final repository = _RetryingVisitRepository();
    final bloc = VisitsBloc(
      getVisits: GetVisits(repository),
      saveVisit: SaveVisit(repository),
      updateVisit: UpdateVisit(repository),
      deleteVisit: DeleteVisit(repository),
      syncVisit: SyncVisit(repository),
    );

    try {
      await bloc.stream.firstWhere((state) => !state.loading);

      bloc.add(const VisitAdded(
        shopName: 'Corner Shop',
        outcome: VisitOutcome.followUp,
        note: 'Try again tomorrow',
      ));

      final failedState = await bloc.stream.firstWhere(
        (state) =>
            state.visits.any((visit) => visit.syncStatus == SyncStatus.failed),
      );
      expect(failedState.visits.single.shopName, 'Corner Shop');
      expect(repository.syncAttempts, 1);

      bloc.add(const RetryVisitsSync());

      final syncedState = await bloc.stream.firstWhere(
        (state) =>
            state.visits.any((visit) => visit.syncStatus == SyncStatus.synced),
      );
      expect(syncedState.visits.single.syncStatus, SyncStatus.synced);
      expect(repository.syncAttempts, 2);
    } finally {
      await bloc.close();
    }
  });
}

class _RetryingVisitRepository implements VisitRepository {
  final List<Visit> _visits = [];
  int syncAttempts = 0;

  @override
  Future<List<Visit>> getVisits() async => List.unmodifiable(_visits);

  @override
  Future<void> saveVisit(Visit visit) async {
    _visits.insert(0, visit);
  }

  @override
  Future<void> updateVisit(Visit visit) async {
    final index = _visits.indexWhere((item) => item.id == visit.id);
    if (index >= 0) _visits[index] = visit;
  }

  @override
  Future<void> deleteVisit(String id) async {
    _visits.removeWhere((visit) => visit.id == id);
  }

  @override
  Future<bool> syncVisit(Visit visit) async {
    syncAttempts++;
    final status =
        syncAttempts == 1 ? SyncStatus.failed : SyncStatus.synced;
    await updateVisit(visit.copyWith(syncStatus: status));
    return status == SyncStatus.synced;
  }
}
