import '../entities/visit.dart';
abstract interface class VisitRepository {
  Future<List<Visit>> getVisits();
  Future<void> saveVisit(Visit visit);
  Future<void> updateVisit(Visit visit);
  Future<bool> syncVisit(Visit visit);
}
