import 'dart:math';

class ApiResponse {
  const ApiResponse({required this.statusCode});

  final int statusCode;

  bool get isSuccessful => statusCode >= 200 && statusCode < 300;
}

abstract interface class ApiService {
  Future<ApiResponse> post(
    String path, {
    required Map<String, Object?> body,
  });
}

/// Local API stub used until a real HTTP implementation is configured.
class FakeApiService implements ApiService {
  FakeApiService({Random? random}) : _random = random ?? Random();

  final Random _random;

  @override
  Future<ApiResponse> post(
    String path, {
    required Map<String, Object?> body,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (path != '/visits' || body.isEmpty) {
      return const ApiResponse(statusCode: 400);
    }
    if (_random.nextInt(4) == 0) {
      return const ApiResponse(statusCode: 503);
    }
    return const ApiResponse(statusCode: 201);
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}
