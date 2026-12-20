import '../entities/visit.dart';
abstract interface class VisitRepository {
  Future<List<Visit>> getVisits();
  Future<void> saveVisit(Visit visit);
  Future<void> updateVisit(Visit visit);
  Future<void> deleteVisit(String id);
  Future<bool> syncVisit(Visit visit);
}
