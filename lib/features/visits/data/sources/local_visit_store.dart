import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/entities/visit.dart';

class LocalVisitStore {
  LocalVisitStore(this.storage);

  static const _key = 'field_agent.visits.v1';
  final FlutterSecureStorage storage;

  Future<List<Visit>> readAll() async {
    final raw = await storage.read(key: _key);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Visit.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> writeAll(List<Visit> visits) => storage.write(
        key: _key,
        value: jsonEncode(visits.map((visit) => visit.toJson()).toList()),
      );
}
