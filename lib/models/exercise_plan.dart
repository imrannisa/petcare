import 'dart:convert';

class ExercisePlan {
  final String petName;
  final String activity;
  final String duration;
  final String note;
  final String level;
  final bool isCompleted;

  ExercisePlan({
    required this.petName,
    required this.activity,
    required this.duration,
    required this.note,
    required this.level,
    required this.isCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'petName': petName,
      'activity': activity,
      'duration': duration,
      'note': note,
      'level': level,
      'isCompleted': isCompleted,
    };
  }

  factory ExercisePlan.fromMap(Map<String, dynamic> map) {
    return ExercisePlan(
      petName: map['petName'] ?? '',
      activity: map['activity'] ?? '',
      duration: map['duration'] ?? '',
      note: map['note'] ?? '',
      level: map['level'] ?? 'Orta',
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ExercisePlan.fromJson(String source) =>
      ExercisePlan.fromMap(jsonDecode(source) as Map<String, dynamic>);

  ExercisePlan copyWith({
    String? petName,
    String? activity,
    String? duration,
    String? note,
    String? level,
    bool? isCompleted,
  }) {
    return ExercisePlan(
      petName: petName ?? this.petName,
      activity: activity ?? this.activity,
      duration: duration ?? this.duration,
      note: note ?? this.note,
      level: level ?? this.level,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}