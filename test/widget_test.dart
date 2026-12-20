import 'package:flutter_test/flutter_test.dart';

import 'package:field_agent/features/visits/domain/entities/visit.dart';

void main() {
  test('visit JSON round trip preserves outcome, date, and sync state', () {
    final visit = Visit(
      id: 'visit-1',
      shopName: 'Corner Shop',
      outcome: VisitOutcome.followUp,
      note: 'Return tomorrow',
      visitedAt: DateTime(2026, 12, 20, 9, 30),
      photoPath: '/app/documents/visit_photos/shop.jpg',
      syncStatus: SyncStatus.failed,
    );

    final restored = Visit.fromJson(visit.toJson());

    expect(restored.id, visit.id);
    expect(restored.shopName, visit.shopName);
    expect(restored.outcome, visit.outcome);
    expect(restored.note, visit.note);
    expect(restored.photoPath, visit.photoPath);
    expect(restored.visitedAt, visit.visitedAt);
    expect(restored.syncStatus, visit.syncStatus);
  });
}
