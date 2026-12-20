import '../entities/visit.dart';
import '../repositories/visit_photo_repository.dart';
import '../repositories/visit_repository.dart';

class GetVisits {
  const GetVisits(this.repository);
  final VisitRepository repository;
  Future<List<Visit>> call() => repository.getVisits();
}

class SaveVisit {
  const SaveVisit(this.repository);
  final VisitRepository repository;
  Future<void> call(Visit visit) => repository.saveVisit(visit);
}

class UpdateVisit {
  const UpdateVisit(this.repository);
  final VisitRepository repository;
  Future<void> call(Visit visit) => repository.updateVisit(visit);
}

class DeleteVisit {
  const DeleteVisit(this.repository);
  final VisitRepository repository;
  Future<void> call(String id) => repository.deleteVisit(id);
}

class SyncVisit {
  const SyncVisit(this.repository);
  final VisitRepository repository;
  Future<bool> call(Visit visit) => repository.syncVisit(visit);
}

class CaptureShopFrontPhoto {
  const CaptureShopFrontPhoto(this.repository);
  final VisitPhotoRepository repository;
  Future<String?> call() => repository.captureShopFrontPhoto();
}
