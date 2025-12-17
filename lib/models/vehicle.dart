class Vehicle {
  final int? id;
  final String plateNumber;
  final String ownerName;
  final String type; // Motor / Mobil
  final String category; // Mahasiswa / Dosen / Tamu

  Vehicle({
    this.id,
    required this.plateNumber,
    required this.ownerName,
    required this.type,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plateNumber': plateNumber,
      'ownerName': ownerName,
      'type': type,
      'category': category,
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as int?,
      plateNumber: map['plateNumber'] ?? '',
      ownerName: map['ownerName'] ?? '',
      type: map['type'] ?? '',
      category: map['category'] ?? '',
    );
  }
}
