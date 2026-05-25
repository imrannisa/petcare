import 'dart:convert';

class Vaccine {
  final String petName;
  final String petType;
  final String name;
  final String date;
  final int repeatMonths;
  final String nextDate;

  Vaccine({
    required this.petName,
    required this.petType,
    required this.name,
    required this.date,
    required this.repeatMonths,
    required this.nextDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'petName': petName,
      'petType': petType,
      'name': name,
      'date': date,
      'repeatMonths': repeatMonths,
      'nextDate': nextDate,
    };
  }

  factory Vaccine.fromMap(Map<String, dynamic> map) {
    return Vaccine(
      petName: map['petName'] ?? '',
      petType: map['petType'] ?? '',
      name: map['name'] ?? '',
      date: map['date'] ?? '',
      repeatMonths: map['repeatMonths'] ?? 0,
      nextDate: map['nextDate'] ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Vaccine.fromJson(String source) =>
      Vaccine.fromMap(jsonDecode(source) as Map<String, dynamic>);
}