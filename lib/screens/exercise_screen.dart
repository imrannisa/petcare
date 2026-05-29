import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../models/exercise_plan.dart';
import '../services/pet_storage.dart';
import '../services/exercise_storage.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final TextEditingController _activityController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  List<Pet> _pets = [];
  String? _selectedPet;
  List<ExercisePlan> _plans = [];

  String _selectedLevel = 'Orta';
  final int weeklyTargetMinutes = 150;

  final List<String> levels = ['Hafif', 'Orta', 'Yoğun'];

  final List<Map<String, String>> quickSuggestions = [
    {
      'activity': 'Kısa Yürüyüş',
      'duration': '15',
      'note': 'Hafif tempo',
      'level': 'Hafif',
    },
    {
      'activity': 'Orta Tempo Yürüyüş',
      'duration': '30',
      'note': 'Günlük öneri',
      'level': 'Orta',
    },
    {
      'activity': 'Top Oyunları',
      'duration': '20',
      'note': 'Enerji atımı için',
      'level': 'Orta',
    },
    {
      'activity': 'Koşu',
      'duration': '25',
      'note': 'Açık alanda yapılabilir',
      'level': 'Yoğun',
    },
    {
      'activity': 'Ev İçi Oyun',
      'duration': '10',
      'note': 'Kediler için uygun',
      'level': 'Hafif',
    },
    {
      'activity': 'Zihinsel Aktivite',
      'duration': '15',
      'note': 'Oyuncak ile',
      'level': 'Hafif',
    },
  ];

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
        _selectedPet ??= _pets.first.name;
        loadPlans();
      }
    });
  }

  void loadPlans() {
    if (_selectedPet == null) return;

    setState(() {
      _plans = ExerciseStorage.getExercisePlansByPet(_selectedPet!);
    });
  }

  Pet? get selectedPet {
    try {
      return _pets.firstWhere((pet) => pet.name == _selectedPet);
    } catch (_) {
      return null;
    }
  }

  int get totalExerciseMinutes {
    int total = 0;
    for (var plan in _plans) {
      total += int.tryParse(plan.duration) ?? 0;
    }
    return total;
  }

  int get completedExerciseCount {
    return _plans.where((plan) => plan.isCompleted).length;
  }

  int get completedMinutes {
    int total = 0;
    for (var plan in _plans.where((p) => p.isCompleted)) {
      total += int.tryParse(plan.duration) ?? 0;
    }
    return total;
  }

  double get weeklyProgress {
    if (weeklyTargetMinutes == 0) return 0;
    final value = completedMinutes / weeklyTargetMinutes;
    return value.clamp(0, 1);
  }

  Future<void> addPlan() async {
    if (_selectedPet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Önce bir hayvan seçin')),
      );
      return;
    }

    if (_activityController.text.trim().isEmpty ||
        _durationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen egzersiz türü ve süre girin')),
      );
      return;
    }

    final plan = ExercisePlan(
      petName: _selectedPet!,
      activity: _activityController.text.trim(),
      duration: _durationController.text.trim(),
      note: _noteController.text.trim(),
      level: _selectedLevel,
      isCompleted: false,
    );

    await ExerciseStorage.addExercisePlan(plan);

    _activityController.clear();
    _durationController.clear();
    _noteController.clear();
    _selectedLevel = 'Orta';

    loadPlans();
  }

  Future<void> deletePlan(int index) async {
    if (_selectedPet == null) return;
    await ExerciseStorage.deleteExercisePlanByPet(_selectedPet!, index);
    loadPlans();
  }

  Future<void> toggleCompleted(int index, ExercisePlan plan, bool value) async {
    if (_selectedPet == null) return;

    final updatedPlan = plan.copyWith(isCompleted: value);

    await ExerciseStorage.updateExercisePlanByPet(
      _selectedPet!,
      index,
      updatedPlan,
    );

    loadPlans();
  }

  void fillSuggestion(Map<String, String> suggestion) {
    setState(() {
      _activityController.text = suggestion['activity'] ?? '';
      _durationController.text = suggestion['duration'] ?? '';
      _noteController.text = suggestion['note'] ?? '';
      _selectedLevel = suggestion['level'] ?? 'Orta';
    });
  }

  Color levelColor(String level) {
    switch (level) {
      case 'Hafif':
        return Colors.green;
      case 'Orta':
        return Colors.orange;
      case 'Yoğun':
        return Colors.red;
      default:
        return Colors.teal;
    }
  }
  Map<String, String> getBreedExerciseRecommendation(Pet pet) {
  final type = pet.type.toLowerCase();
  final breed = pet.breed.toLowerCase();

  if (type.contains('kedi')) {
    return {
      'title': '${pet.name} için kedi egzersiz önerisi',
      'description':
          'Kediler için kısa süreli ama sık oyun seansları önerilir. Tırmanma, oyuncak avlama ve zihinsel aktivite günlük bakım için faydalıdır.',
      'duration': '10-20 dk',
      'level': 'Hafif',
    };
  }

  if (breed.contains('weimaraner')) {
    return {
      'title': '${pet.name} için yüksek enerji önerisi',
      'description':
          'Weimaraner yüksek enerjili bir ırktır. Günlük uzun yürüyüş, koşu ve oyun aktiviteleri önerilir.',
      'duration': '60-90 dk',
      'level': 'Yoğun',
    };
  }

  if (breed.contains('toy terrier') ||
      breed.contains('chihuahua') ||
      breed.contains('pomeranian')) {
    return {
      'title': '${pet.name} için küçük ırk önerisi',
      'description':
          'Küçük ırklar için kısa yürüyüşler ve ev içi oyunlar yeterlidir. Aşırı yorucu aktivitelerden kaçınılmalıdır.',
      'duration': '20-30 dk',
      'level': 'Hafif',
    };
  }

  if (breed.contains('golden') ||
      breed.contains('labrador') ||
      breed.contains('husky') ||
      breed.contains('border collie')) {
    return {
      'title': '${pet.name} için aktif ırk önerisi',
      'description':
          'Bu cinsler hareketli yapıya sahiptir. Günlük yürüyüş, koşu ve oyun aktiviteleri düzenli yapılmalıdır.',
      'duration': '45-75 dk',
      'level': 'Orta',
    };
  }

  return {
    'title': '${pet.name} için genel egzersiz önerisi',
    'description':
        'Günlük düzenli yürüyüş ve oyun aktiviteleri fiziksel sağlık ve stres kontrolü için önerilir.',
    'duration': '30 dk',
    'level': 'Orta',
  };
}
Widget _buildSmartExerciseRecommendation(Pet pet) {
  final recommendation = getBreedExerciseRecommendation(pet);
  final color = levelColor(recommendation['level'] ?? 'Orta');

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              child: Icon(Icons.auto_awesome, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                recommendation['title'] ?? 'Egzersiz önerisi',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          recommendation['description'] ?? '',
          style: TextStyle(
            color: Colors.grey.shade700,
            fontSize: 14,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(
              avatar: const Icon(Icons.timer, size: 18),
              label: Text('Önerilen süre: ${recommendation['duration']}'),
              backgroundColor: Colors.teal.shade50,
            ),
            Chip(
              avatar: Icon(Icons.local_fire_department, size: 18, color: color),
              label: Text('Seviye: ${recommendation['level']}'),
              backgroundColor: color.withOpacity(0.12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _activityController.text =
                    pet.type.toLowerCase().contains('kedi')
                        ? 'Ev İçi Oyun'
                        : 'Yürüyüş';
                _durationController.text =
                    (recommendation['duration'] ?? '30 dk')
                        .replaceAll(' dk', '')
                        .split('-')
                        .first
                        .trim();
                _noteController.text = recommendation['description'] ?? '';
                _selectedLevel = recommendation['level'] ?? 'Orta';
              });
            },
            icon: const Icon(Icons.add_task),
            label: const Text('Bu Öneriyi Forma Aktar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.teal,
              side: const BorderSide(color: Colors.teal),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

  void showEditDialog(int index, ExercisePlan plan) {
    final activityController = TextEditingController(text: plan.activity);
    final durationController = TextEditingController(text: plan.duration);
    final noteController = TextEditingController(text: plan.note);
    String selectedLevel = plan.level;
    bool isCompleted = plan.isCompleted;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Egzersiz Planını Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: activityController,
                  decoration: const InputDecoration(labelText: 'Egzersiz Türü'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: durationController,
                  decoration: const InputDecoration(labelText: 'Süre (dk)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedLevel,
                  decoration: const InputDecoration(labelText: 'Seviye'),
                  items: levels
                      .map(
                        (level) => DropdownMenuItem(
                          value: level,
                          child: Text(level),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      selectedLevel = value;
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(labelText: 'Not'),
                ),
                const SizedBox(height: 10),
                StatefulBuilder(
                  builder: (context, setInnerState) {
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tamamlandı'),
                      value: isCompleted,
                      onChanged: (value) {
                        setInnerState(() {
                          isCompleted = value ?? false;
                        });
                      },
                    );
                  },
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
                if (_selectedPet == null) return;

                final updatedPlan = ExercisePlan(
                  petName: _selectedPet!,
                  activity: activityController.text.trim(),
                  duration: durationController.text.trim(),
                  note: noteController.text.trim(),
                  level: selectedLevel,
                  isCompleted: isCompleted,
                );

                await ExerciseStorage.updateExercisePlanByPet(
                  _selectedPet!,
                  index,
                  updatedPlan,
                );

                if (!mounted) return;
                Navigator.pop(context);
                loadPlans();
              },
              child: const Text('Kaydet'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _activityController.dispose();
    _durationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pet = selectedPet;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Egzersiz Planı'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: _pets.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.pets, size: 70, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'Önce Evcil Hayvanlarım bölümünden hayvan ekleyin',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.teal.shade100,
                            child: const Icon(
                              Icons.directions_run,
                              color: Colors.teal,
                            ),
                          ),
                          const SizedBox(width: 14),
                        
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pet?.name ?? '-',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pet != null ? '${pet.type} • ${pet.age} yaş' : '',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Toplam plan: ${_plans.length}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Toplam süre: $totalExerciseMinutes dk',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tamamlanan: $completedExerciseCount',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (pet != null) ...[
  _buildSmartExerciseRecommendation(pet),
  const SizedBox(height: 14),
],

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Haftalık Hedef',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '$completedMinutes / $weeklyTargetMinutes dk tamamlandı',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: weeklyProgress,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView(
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Yeni Egzersiz Planı Ekle',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                DropdownButtonFormField<String>(
                                  value: _selectedPet,
                                  decoration: const InputDecoration(
                                    labelText: 'Hayvan Seç',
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
                                      _selectedPet = value;
                                    });
                                    loadPlans();
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _activityController,
                                  decoration: const InputDecoration(
                                    labelText: 'Egzersiz Türü',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _durationController,
                                  decoration: const InputDecoration(
                                    labelText: 'Süre (dk)',
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  value: _selectedLevel,
                                  decoration: const InputDecoration(
                                    labelText: 'Egzersiz Seviyesi',
                                  ),
                                  items: levels
                                      .map(
                                        (level) => DropdownMenuItem(
                                          value: level,
                                          child: Text(level),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedLevel = value;
                                      });
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _noteController,
                                  decoration: const InputDecoration(
                                    labelText: 'Not (isteğe bağlı)',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                const Text(
                                  'Hazır Öneriler',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: quickSuggestions.map((suggestion) {
                                    return ActionChip(
                                      label: Text(suggestion['activity']!),
                                      onPressed: () => fillSuggestion(suggestion),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: addPlan,
                                    icon: const Icon(Icons.add),
                                    label: const Text('Egzersiz Ekle'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedPet == null
                                  ? 'Kayıtlı Egzersiz Planları'
                                  : '$_selectedPet için planlar',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_plans.isNotEmpty)
                              Chip(
                                label: Text('${_plans.length} kayıt'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_plans.isEmpty)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: const [
                                  Icon(
                                    Icons.directions_run,
                                    size: 60,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Henüz egzersiz planı eklenmedi',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Yukarıdaki formu kullanarak ilk planı ekleyebilirsiniz.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ..._plans.asMap().entries.map((entry) {
                            final index = entry.key;
                            final plan = entry.value;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Checkbox(
                                          value: plan.isCompleted,
                                          onChanged: (value) async {
                                            await toggleCompleted(
                                              index,
                                              plan,
                                              value ?? false,
                                            );
                                          },
                                        ),
                                        CircleAvatar(
                                          backgroundColor:
                                              Colors.teal.withValues(alpha: 0.12),
                                          child: const Icon(
                                            Icons.directions_run,
                                            color: Colors.teal,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                plan.activity,
                                                style: TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                  decoration: plan.isCompleted
                                                      ? TextDecoration.lineThrough
                                                      : null,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                  Chip(
                                                    label: Text(
                                                      'Süre: ${plan.duration} dk',
                                                    ),
                                                  ),
                                                  Chip(
                                                    label: Text(plan.level),
                                                    backgroundColor: levelColor(
                                                      plan.level,
                                                    ).withValues(alpha: 0.15),
                                                  ),
                                                  Chip(
                                                    label: Text(
                                                      plan.isCompleted
                                                          ? 'Tamamlandı'
                                                          : 'Bekliyor',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Not: ${plan.note.isEmpty ? "Belirtilmedi" : plan.note}',
                                      style: TextStyle(
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        IconButton(
                                          tooltip: 'Düzenle',
                                          icon: const Icon(Icons.edit),
                                          onPressed: () {
                                            showEditDialog(index, plan);
                                          },
                                        ),
                                        IconButton(
                                          tooltip: 'Sil',
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () async {
                                            await deletePlan(index);
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}