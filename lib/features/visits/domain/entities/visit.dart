enum VisitOutcome { sale, followUp, noOrder }
enum SyncStatus { pending, synced, failed }

class Visit {
  const Visit({required this.id, required this.shopName, required this.outcome, required this.note, required this.visitedAt, this.syncStatus = SyncStatus.pending});
  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitedAt;
  final SyncStatus syncStatus;
  Visit copyWith({SyncStatus? syncStatus}) => Visit(id: id, shopName: shopName, outcome: outcome, note: note, visitedAt: visitedAt, syncStatus: syncStatus ?? this.syncStatus);
  Map<String, Object?> toJson() => {'id': id, 'shopName': shopName, 'outcome': outcome.name, 'note': note, 'visitedAt': visitedAt.toIso8601String(), 'syncStatus': syncStatus.name};
  factory Visit.fromJson(Map<String, dynamic> json) => Visit(id: json['id'] as String, shopName: json['shopName'] as String, outcome: VisitOutcome.values.byName(json['outcome'] as String), note: json['note'] as String, visitedAt: DateTime.parse(json['visitedAt'] as String), syncStatus: SyncStatus.values.byName(json['syncStatus'] as String));
}
