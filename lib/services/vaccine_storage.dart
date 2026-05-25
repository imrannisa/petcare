import 'package:hive_flutter/hive_flutter.dart';
import '../models/vaccine.dart';

class VaccineStorage {
  static final Box _box = Hive.box('vaccinesBox');

  static Future<void> addVaccine(Vaccine vaccine) async {
    await _box.add(vaccine.toJson());
  }

  static List<Vaccine> getVaccinesByPet(String petName) {
    return _box.values
        .map((e) => Vaccine.fromJson(e as String))
        .where((vaccine) => vaccine.petName == petName)
        .toList()
        .reversed
        .toList();
  }

  static List<Vaccine> getAllVaccines() {
    return _box.values
        .map((e) => Vaccine.fromJson(e as String))
        .toList();
  }

  static Future<void> deleteVaccineByPet(String petName, int index) async {
    final allVaccines = _box.values
        .map((e) => Vaccine.fromJson(e as String))
        .toList();

    final filteredIndexes = <int>[];
    for (int i = 0; i < allVaccines.length; i++) {
      if (allVaccines[i].petName == petName) {
        filteredIndexes.add(i);
      }
    }

    if (index >= 0 && index < filteredIndexes.length) {
      final realIndex = filteredIndexes.reversed.toList()[index];
      await _box.deleteAt(realIndex);
    }
  }
}