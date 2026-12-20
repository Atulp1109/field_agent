import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../sources/local_visit_store.dart';
import '../sources/visit_remote_data_source.dart';

class LocalVisitRepository implements VisitRepository {
  LocalVisitRepository(this.store, this.remoteDataSource);

  final LocalVisitStore store;
  final VisitRemoteDataSource remoteDataSource;

  @override
  Future<List<Visit>> getVisits() => store.readAll();

  @override
  Future<void> saveVisit(Visit visit) async {
    final visits = await store.readAll();
    await store.writeAll([visit, ...visits]);
  }

  @override
  Future<void> updateVisit(Visit visit) async {
    final visits = await store.readAll();
    await store.writeAll(
      visits.map((item) => item.id == visit.id ? visit : item).toList(),
    );
  }

  @override
  Future<bool> syncVisit(Visit visit) async {
    try {
      await remoteDataSource.uploadVisit(visit);
      await updateVisit(visit.copyWith(syncStatus: SyncStatus.synced));
      return true;
    } catch (_) {
      await updateVisit(visit.copyWith(syncStatus: SyncStatus.failed));
      return false;
    }
  }
}
