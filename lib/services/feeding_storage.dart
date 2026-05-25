import 'package:hive_flutter/hive_flutter.dart';
import '../models/feeding_plan.dart';

class FeedingStorage {
  static final Box _box = Hive.box('feedingBox');

  static Future<void> addFeedingPlan(FeedingPlan feedingPlan) async {
    await _box.add(feedingPlan.toJson());
  }

  static List<FeedingPlan> getFeedingPlansByPet(String petName) {
    return _box.values
        .map((e) => FeedingPlan.fromJson(e as String))
        .where((plan) => plan.petName == petName)
        .toList()
        .reversed
        .toList();
  }

  static Future<void> deleteFeedingPlanByPet(String petName, int index) async {
    final allPlans = _box.values
        .map((e) => FeedingPlan.fromJson(e as String))
        .toList();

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
}