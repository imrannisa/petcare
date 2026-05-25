import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../models/feeding_plan.dart';
import '../services/pet_storage.dart';
import '../services/feeding_storage.dart';

class FeedingScreen extends StatefulWidget {
  const FeedingScreen({super.key});

  @override
  State<FeedingScreen> createState() => _FeedingScreenState();
}

class _FeedingScreenState extends State<FeedingScreen> {
  final TextEditingController _foodTypeController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  List<Pet> _pets = [];
  String? _selectedPetName;
  String _selectedMealTime = 'Sabah';
  List<FeedingPlan> _feedingPlans = [];

  final List<String> mealTimes = ['Sabah', 'Öğle', 'Akşam'];

  @override
  void initState() {
    super.initState();
    loadPets();
  }

  void loadPets() {
    final pets = PetStorage.getPets();
    setState(() {
      _pets = pets;
      if (_pets.isNotEmpty) {
        _selectedPetName ??= _pets.first.name;
        loadFeedingPlans();
      }
    });
  }

  void loadFeedingPlans() {
    if (_selectedPetName == null) {
      setState(() {
        _feedingPlans = [];
      });
      return;
    }

    setState(() {
      _feedingPlans = FeedingStorage.getFeedingPlansByPet(_selectedPetName!);
    });
  }

  Future<void> _addFeedingPlan() async {
    if (_selectedPetName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Önce bir hayvan seçin')),
      );
      return;
    }

    if (_foodTypeController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen mama türü ve miktarı girin')),
      );
      return;
    }

    final feedingPlan = FeedingPlan(
      petName: _selectedPetName!,
      mealTime: _selectedMealTime,
      foodType: _foodTypeController.text.trim(),
      amount: _amountController.text.trim(),
      note: _noteController.text.trim(),
    );

    await FeedingStorage.addFeedingPlan(feedingPlan);

    _foodTypeController.clear();
    _amountController.clear();
    _noteController.clear();

    loadFeedingPlans();
  }

  Future<void> _deleteFeedingPlan(int index) async {
    if (_selectedPetName == null) return;
    await FeedingStorage.deleteFeedingPlanByPet(_selectedPetName!, index);
    loadFeedingPlans();
  }

  @override
  void dispose() {
    _foodTypeController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showEditDialog(int index, FeedingPlan plan) {
    final foodController = TextEditingController(text: plan.foodType);
    final amountController = TextEditingController(text: plan.amount);
    final noteController = TextEditingController(text: plan.note);
    String selectedMeal = plan.mealTime;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Beslenme Planını Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedMeal,
                  decoration: const InputDecoration(labelText: 'Öğün'),
                  items: mealTimes
                      .map(
                        (meal) => DropdownMenuItem(
                          value: meal,
                          child: Text(meal),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      selectedMeal = value;
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: foodController,
                  decoration: const InputDecoration(labelText: 'Mama Türü'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Miktar'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Not'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_selectedPetName == null) return;

                await FeedingStorage.deleteFeedingPlanByPet(
                  _selectedPetName!,
                  index,
                );

                final updatedPlan = FeedingPlan(
                  petName: _selectedPetName!,
                  mealTime: selectedMeal,
                  foodType: foodController.text.trim(),
                  amount: amountController.text.trim(),
                  note: noteController.text.trim(),
                );

                await FeedingStorage.addFeedingPlan(updatedPlan);
                Navigator.pop(context);
                loadFeedingPlans();
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beslenme Planı')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _pets.isEmpty
            ? const Center(
                child: Text('Önce Evcil Hayvanlarım bölümünden hayvan ekleyin'),
              )
            : Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedPetName,
                    decoration: const InputDecoration(
                      labelText: 'Hayvan Seçin',
                      border: OutlineInputBorder(),
                    ),
                    items: _pets
                        .map(
                          (pet) => DropdownMenuItem(
                            value: pet.name,
                            child: Text(pet.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedPetName = value;
                      });
                      loadFeedingPlans();
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedMealTime,
                    decoration: const InputDecoration(
                      labelText: 'Öğün',
                      border: OutlineInputBorder(),
                    ),
                    items: mealTimes
                        .map(
                          (meal) => DropdownMenuItem(
                            value: meal,
                            child: Text(meal),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedMealTime = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _foodTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Mama Türü',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Miktar',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteController,
                    decoration: const InputDecoration(
                      labelText: 'Not (isteğe bağlı)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _addFeedingPlan,
                    child: const Text('Beslenme Planı Ekle'),
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text(
                    _selectedPetName == null
                        ? 'Kayıtlı Beslenme Planları'
                        : '$_selectedPetName için kayıtlı beslenme planları',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Expanded(
                    child: _feedingPlans.isEmpty
                        ? const Center(
                            child: Text('Henüz beslenme planı eklenmedi'),
                          )
                        : ListView.builder(
                            itemCount: _feedingPlans.length,
                            itemBuilder: (context, index) {
                              final plan = _feedingPlans[index];
                              return Card(
                                child: ListTile(
                                  leading: const Icon(Icons.restaurant),
                                  title: Text(
                                    '${plan.mealTime} - ${plan.foodType}',
                                  ),
                                  subtitle: Text(
                                    'Miktar: ${plan.amount}\nNot: ${plan.note.isEmpty ? "-" : plan.note}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () {
                                          _showEditDialog(index, plan);
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                        onPressed: () async {
                                          await _deleteFeedingPlan(index);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}