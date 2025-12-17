class Student {
  int? id;
  String nim;
  String name;
  String major;
  String phone;

  Student({
    this.id,
    required this.nim,
    required this.name,
    required this.major,
    required this.phone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nim': nim,
      'name': name,
      'major': major,
      'phone': phone,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'],
      nim: map['nim'],
      name: map['name'],
      major: map['major'],
      phone: map['phone'],
    );
  }
}
