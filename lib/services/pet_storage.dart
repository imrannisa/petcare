import 'package:hive_flutter/hive_flutter.dart';
import '../models/pet.dart';

class PetStorage {
  static final Box _box = Hive.box('petsBox');

  static Future<void> addPet(Pet pet) async {
    await _box.add(pet.toJson());
  }

  static List<Pet> getPets() {
    return _box.values
        .map((e) => Pet.fromJson(e as String))
        .toList()
        .reversed
        .toList();
  }

  static Future<void> deletePet(int index) async {
    final reversedIndex = _box.length - 1 - index;
    await _box.deleteAt(reversedIndex);
  }
}