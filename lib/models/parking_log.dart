class ParkingLog {
  final int? id;
  final String plateNumber;
  final DateTime timeIn;
  final DateTime? timeOut;
  final String userId; // ⬅️ PEMILIK LOG

  ParkingLog({
    this.id,
    required this.plateNumber,
    required this.timeIn,
    this.timeOut,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plateNumber': plateNumber,
      'timeIn': timeIn.toIso8601String(),
      'timeOut': timeOut?.toIso8601String(),
      'userId': userId,
    };
  }

  factory ParkingLog.fromMap(Map<String, dynamic> map) {
    return ParkingLog(
      id: map['id'] as int?,
      plateNumber: map['plateNumber'] ?? '',
      timeIn: DateTime.parse(map['timeIn']),
      timeOut:
          map['timeOut'] != null ? DateTime.parse(map['timeOut']) : null,
      userId: map['userId'] ?? '',
    );
  }
}
