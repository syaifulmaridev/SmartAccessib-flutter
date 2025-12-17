class Employee {
  int? id;
  String nip;
  String name;
  String position; // jabatan
  String phone;

  Employee({
    this.id,
    required this.nip,
    required this.name,
    required this.position,
    required this.phone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nip': nip,
      'name': name,
      'position': position,
      'phone': phone,
    };
  }

  factory Employee.fromMap(Map<String, dynamic> map) {
    return Employee(
      id: map['id'],
      nip: map['nip'],
      name: map['name'],
      position: map['position'],
      phone: map['phone'],
    );
  }
}
