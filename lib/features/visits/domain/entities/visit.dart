enum VisitOutcome { sale, followUp, noOrder }

enum SyncStatus { pending, synced, failed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitedAt,
    this.photoPath,
    this.syncStatus = SyncStatus.pending,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitedAt;
  final String? photoPath;
  final SyncStatus syncStatus;

  Visit copyWith({
    String? shopName,
    VisitOutcome? outcome,
    String? note,
    DateTime? visitedAt,
    String? photoPath,
    bool clearPhoto = false,
    SyncStatus? syncStatus,
  }) =>
      Visit(
        id: id,
        shopName: shopName ?? this.shopName,
        outcome: outcome ?? this.outcome,
        note: note ?? this.note,
        visitedAt: visitedAt ?? this.visitedAt,
        photoPath: clearPhoto ? null : photoPath ?? this.photoPath,
        syncStatus: syncStatus ?? this.syncStatus,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'shopName': shopName,
        'outcome': outcome.name,
        'note': note,
        'visitedAt': visitedAt.toIso8601String(),
        'photoPath': photoPath,
        'syncStatus': syncStatus.name,
      };

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
        id: json['id'] as String,
        shopName: json['shopName'] as String,
        outcome: VisitOutcome.values.byName(json['outcome'] as String),
        note: json['note'] as String,
        visitedAt: DateTime.parse(json['visitedAt'] as String),
        photoPath: json['photoPath'] as String?,
        syncStatus: SyncStatus.values.byName(json['syncStatus'] as String),
      );
}
