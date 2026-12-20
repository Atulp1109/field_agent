import '../entities/visit.dart';
import '../repositories/visit_repository.dart';
class GetVisits { const GetVisits(this.repository); final VisitRepository repository; Future<List<Visit>> call() => repository.getVisits(); }
class SaveVisit { const SaveVisit(this.repository); final VisitRepository repository; Future<void> call(Visit visit) => repository.saveVisit(visit); }
class SyncVisit { const SyncVisit(this.repository); final VisitRepository repository; Future<bool> call(Visit visit) => repository.syncVisit(visit); }
