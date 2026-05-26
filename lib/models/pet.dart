import 'dart:convert';
import 'dart:io';

class Pet {
  final String name;
  final String type;
  final String breed;
  final String age;
  final List<String> colors;
  final String? imagePath;

  Pet({
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.colors,
    this.imagePath,
  });

  File? get image => imagePath != null ? File(imagePath!) : null;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'breed': breed,
      'age': age,
      'colors': colors,
      'imagePath': imagePath,
    };
  }

  factory Pet.fromMap(Map<String, dynamic> map) {
    return Pet(
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      breed: map['breed'] ?? '',
      age: map['age'] ?? '',
      colors: List<String>.from(map['colors'] ?? []),
      imagePath: map['imagePath'],
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Pet.fromJson(String source) =>
      Pet.fromMap(jsonDecode(source) as Map<String, dynamic>);
}