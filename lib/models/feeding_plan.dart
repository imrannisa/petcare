import 'dart:convert';

class FeedingPlan {
  final String petName;
  final String mealTime;
  final String foodType;
  final String amount;
  final String note;

  FeedingPlan({
    required this.petName,
    required this.mealTime,
    required this.foodType,
    required this.amount,
    required this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'petName': petName,
      'mealTime': mealTime,
      'foodType': foodType,
      'amount': amount,
      'note': note,
    };
  }

  factory FeedingPlan.fromMap(Map<String, dynamic> map) {
    return FeedingPlan(
      petName: map['petName'] ?? '',
      mealTime: map['mealTime'] ?? '',
      foodType: map['foodType'] ?? '',
      amount: map['amount'] ?? '',
      note: map['note'] ?? '',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory FeedingPlan.fromJson(String source) =>
      FeedingPlan.fromMap(jsonDecode(source) as Map<String, dynamic>);
}