import 'package:hive_flutter/hive_flutter.dart';
import '../models/exercise_plan.dart';

class ExerciseStorage {
  static final Box _box = Hive.box('exerciseBox');

  static Future<void> addExercisePlan(ExercisePlan plan) async {
    await _box.add(plan.toJson());
  }

  static List<ExercisePlan> getExercisePlansByPet(String petName) {
    return _box.values
        .map((e) => ExercisePlan.fromJson(e as String))
        .where((plan) => plan.petName == petName)
        .toList()
        .reversed
        .toList();
  }

  static Future<void> deleteExercisePlanByPet(String petName, int index) async {
    final allPlans =
        _box.values.map((e) => ExercisePlan.fromJson(e as String)).toList();

    final filteredIndexes = <int>[];

    for (int i = 0; i < allPlans.length; i++) {
      if (allPlans[i].petName == petName) {
        filteredIndexes.add(i);
      }
    }

    if (index >= 0 && index < filteredIndexes.length) {
      final realIndex = filteredIndexes.reversed.toList()[index];
      await _box.deleteAt(realIndex);
    }
  }

  static Future<void> updateExercisePlanByPet(
    String petName,
    int index,
    ExercisePlan updatedPlan,
  ) async {
    final allPlans =
        _box.values.map((e) => ExercisePlan.fromJson(e as String)).toList();

    final filteredIndexes = <int>[];

    for (int i = 0; i < allPlans.length; i++) {
      if (allPlans[i].petName == petName) {
        filteredIndexes.add(i);
      }
    }

    if (index >= 0 && index < filteredIndexes.length) {
      final realIndex = filteredIndexes.reversed.toList()[index];
      await _box.putAt(realIndex, updatedPlan.toJson());
    }
  }
}