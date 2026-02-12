
class DistributionRecord {
  final int? id;
  final int beneficiaryId;
  final int quantity; // Changed from bagsCount
  final DateTime distributedAt; // Changed from distributionDate
  final String? notes;
  final DateTime createdAt;

  DistributionRecord({
    this.id,
    required this.beneficiaryId,
    required this.quantity,
    required this.distributedAt,
    this.notes,
    required this.createdAt,
  });

  // copyWith method
  DistributionRecord copyWith({
    int? id,
    int? beneficiaryId,
    int? quantity,
    DateTime? distributedAt,
    String? notes,
    DateTime? createdAt,
  }) {
    return DistributionRecord(
      id: id ?? this.id,
      beneficiaryId: beneficiaryId ?? this.beneficiaryId,
      quantity: quantity ?? this.quantity,
      distributedAt: distributedAt ?? this.distributedAt,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'beneficiaryId': beneficiaryId,
      'quantity': quantity, // Changed from bagsCount
      'distributedAt': distributedAt.toIso8601String(), // Changed from distributionDate
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DistributionRecord.fromMap(Map<String, dynamic> map) {
    return DistributionRecord(
      id: map['id'],
      beneficiaryId: map['beneficiaryId'],
      quantity: map['quantity'], // Changed from bagsCount
      distributedAt: DateTime.parse(map['distributedAt']), // Changed from distributionDate
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
