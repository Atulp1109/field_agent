import '../../../../core/network/api_service.dart';
import '../../domain/entities/visit.dart';

abstract interface class VisitRemoteDataSource {
  Future<void> uploadVisit(Visit visit);
}

class ApiVisitRemoteDataSource implements VisitRemoteDataSource {
  ApiVisitRemoteDataSource(this.apiService);

  final ApiService apiService;

  @override
  Future<void> uploadVisit(Visit visit) async {
    final response = await apiService.post(
      '/visits',
      body: visit.toJson(),
    );
    if (!response.isSuccessful) {
      throw ApiException('Visit upload failed with status ${response.statusCode}.');
    }
  }
}
