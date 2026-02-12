
class Beneficiary {
  final int? id;
  final String name;
  final String? location;
  final String? notes;
  final DateTime createdAt;

  Beneficiary({
    this.id,
    required this.name,
    this.location,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Beneficiary.fromMap(Map<String, dynamic> map) {
    return Beneficiary(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      notes: map['notes'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
