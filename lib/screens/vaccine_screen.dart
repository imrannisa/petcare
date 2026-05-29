import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../models/vaccine.dart';
import '../services/pet_storage.dart';
import '../services/vaccine_storage.dart';

class VaccineOption {
  final String name;
  final String description;
  final int repeatMonths;

  VaccineOption({
    required this.name,
    required this.description,
    required this.repeatMonths,
  });
}

class VaccineScreen extends StatefulWidget {
  const VaccineScreen({super.key});

  @override
  State<VaccineScreen> createState() => _VaccineScreenState();
}

class _VaccineScreenState extends State<VaccineScreen> {
  DateTime? _selectedDate;

  List<Pet> _pets = [];
  String? _selectedPetName;
  List<Vaccine> _vaccines = [];
  String? _selectedVaccineName;

  final List<VaccineOption> catVaccines = [
    VaccineOption(
      name: 'Karma Aşı (FVRCP)',
      description: 'Rhinotracheitis, Calicivirus, Panleukopenia',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'Kuduz',
      description: 'Yasal zorunlu aşı',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'Lösemi (FeLV)',
      description: 'Özellikle dışarı çıkan kediler için önerilir',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'İç Parazit',
      description: '2-3 ayda bir tekrar edilir',
      repeatMonths: 3,
    ),
    VaccineOption(
      name: 'Dış Parazit',
      description: '2-3 ayda bir tekrar edilir',
      repeatMonths: 3,
    ),
  ];

  final List<VaccineOption> dogVaccines = [
    VaccineOption(
      name: 'Karma Aşı (DHPP)',
      description: 'Distemper, Adenovirus, Parvovirus, Parainfluenza',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'Kuduz',
      description: 'Yasal zorunlu aşı',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'Leptospiroz',
      description: 'Bakteriyel enfeksiyona karşı koruma sağlar',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'Bordetella',
      description: 'Kennel cough için önerilir',
      repeatMonths: 12,
    ),
    VaccineOption(
      name: 'İç Parazit',
      description: '2-3 ayda bir tekrar edilir',
      repeatMonths: 3,
    ),
    VaccineOption(
      name: 'Dış Parazit',
      description: '2-3 ayda bir tekrar edilir',
      repeatMonths: 3,
    ),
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
        _selectedPetName ??= _pets.first.name;
        _selectedVaccineName = null;
        loadVaccines();
      }
    });
  }

  void loadVaccines() {
    if (_selectedPetName == null) {
      setState(() {
        _vaccines = [];
      });
      return;
    }

    setState(() {
      _vaccines = VaccineStorage.getVaccinesByPet(_selectedPetName!);
    });
  }

  Pet? get selectedPet {
    try {
      return _pets.firstWhere((pet) => pet.name == _selectedPetName);
    } catch (_) {
      return null;
    }
  }

  List<VaccineOption> get currentVaccineOptions {
    final pet = selectedPet;
    if (pet == null) return [];

    final type = pet.type.toLowerCase();

    if (type.contains('kedi')) {
      return catVaccines;
    } else if (type.contains('köpek') || type.contains('kopek')) {
      return dogVaccines;
    }

    return [];
  }

  VaccineOption? get selectedVaccineOption {
    if (_selectedVaccineName == null) return null;

    try {
      return currentVaccineOptions.firstWhere(
        (v) => v.name == _selectedVaccineName,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  DateTime _addMonths(DateTime date, int months) {
    int newYear = date.year;
    int newMonth = date.month + months;

    while (newMonth > 12) {
      newMonth -= 12;
      newYear++;
    }

    int newDay = date.day;
    int lastDayOfMonth = DateTime(newYear, newMonth + 1, 0).day;

    if (newDay > lastDayOfMonth) {
      newDay = lastDayOfMonth;
    }

    return DateTime(newYear, newMonth, newDay);
  }
DateTime? _parseDate(String dateText) {
  try {
    final parts = dateText.split('.');

    if (parts.length != 3) return null;

    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);

    return DateTime(year, month, day);
  } catch (_) {
    return null;
  }
}

String _getVaccineStatus(String nextDateText) {
  final nextDate = _parseDate(nextDateText);

  if (nextDate == null) return 'Bilinmiyor';

  final today = DateTime.now();
  final todayOnly = DateTime(today.year, today.month, today.day);
  final nextOnly = DateTime(nextDate.year, nextDate.month, nextDate.day);

  final difference = nextOnly.difference(todayOnly).inDays;

  if (difference < 0) {
    return 'Gecikti';
  } else if (difference <= 7) {
    return 'Yaklaşıyor';
  } else {
    return 'Planlandı';
  }
}

Color _getStatusColor(String status) {
  switch (status) {
    case 'Gecikti':
      return Colors.red;
    case 'Yaklaşıyor':
      return Colors.orange;
    case 'Planlandı':
      return Colors.teal;
    default:
      return Colors.grey;
  }
}

IconData _getStatusIcon(String status) {
  switch (status) {
    case 'Gecikti':
      return Icons.warning_amber_rounded;
    case 'Yaklaşıyor':
      return Icons.notifications_active;
    case 'Planlandı':
      return Icons.check_circle;
    default:
      return Icons.info;
  }
}
  Future<void> _addVaccine() async {
    final pet = selectedPet;
    final vaccineOption = selectedVaccineOption;

    if (pet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Önce bir hayvan seçin')),
      );
      return;
    }

    if (vaccineOption == null || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen aşı türü ve tarih seçin')),
      );
      return;
    }

    final nextDate = _addMonths(_selectedDate!, vaccineOption.repeatMonths);

    final vaccine = Vaccine(
      petName: pet.name,
      petType: pet.type,
      name: vaccineOption.name,
      date: _formatDate(_selectedDate!),
      repeatMonths: vaccineOption.repeatMonths,
      nextDate: _formatDate(nextDate),
    );

    await VaccineStorage.addVaccine(vaccine);

    setState(() {
      _selectedDate = null;
      _selectedVaccineName = null;
    });

    loadVaccines();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aşı kaydı eklendi')),
    );
  }

  Future<void> _deleteVaccine(int index) async {
    if (_selectedPetName == null) return;
    await VaccineStorage.deleteVaccineByPet(_selectedPetName!, index);
    loadVaccines();
  }

  @override
  Widget build(BuildContext context) {
    final pet = selectedPet;
    final vaccineOption = selectedVaccineOption;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aşı Takibi'),
        centerTitle: true,
      ),
      body: _pets.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Önce Evcil Hayvanlarım bölümünden hayvan ekleyin',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yeni Aşı Kaydı',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: _selectedPetName,
                          decoration: InputDecoration(
                            labelText: 'Hayvan Seçin',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          items: _pets
                              .map(
                                (pet) => DropdownMenuItem(
                                  value: pet.name,
                                  child: Text('${pet.name} (${pet.type})'),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedPetName = value;
                              _selectedVaccineName = null;
                              _selectedDate = null;
                            });
                            loadVaccines();
                          },
                        ),

                        const SizedBox(height: 14),

                        DropdownButtonFormField<String>(
                          value: _selectedVaccineName,
                          decoration: InputDecoration(
                            labelText: 'Aşı Türü',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          items: currentVaccineOptions
                              .map(
                                (vaccine) => DropdownMenuItem(
                                  value: vaccine.name,
                                  child: Text(vaccine.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedVaccineName = value;
                            });
                          },
                        ),

                        const SizedBox(height: 14),

                        if (pet != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.teal.shade100),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.teal.shade100,
                                  child: Icon(
                                    pet.type.toLowerCase().contains('kedi')
                                        ? Icons.pets
                                        : Icons.pets,
                                    color: Colors.teal,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '${pet.name} - ${pet.type}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 14),

                        if (vaccineOption != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.teal.shade100),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vaccineOption.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.teal,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  vaccineOption.description,
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.repeat,
                                      size: 18,
                                      color: Colors.teal,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Tekrar sıklığı: ${vaccineOption.repeatMonths} ay',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 14),

                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _selectedDate == null
                                        ? 'Tarih seçin'
                                        : 'Seçilen tarih: ${_formatDate(_selectedDate!)}',
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        if (_selectedDate != null && vaccineOption != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.teal.shade100,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.notifications_active,
                                  color: Colors.teal,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Sonraki aşı tarihi: ${_formatDate(_addMonths(_selectedDate!, vaccineOption.repeatMonths))}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.teal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _addVaccine,
                            icon: const Icon(Icons.add),
                            label: const Text('Aşı Kaydet'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _selectedPetName == null
                          ? 'Kayıtlı Aşılar'
                          : '$_selectedPetName için kayıtlı aşılar',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  _vaccines.isEmpty
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'Henüz aşı eklenmedi',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 15),
                          ),
                        )
                      : ListView.builder(
                          itemCount: _vaccines.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            final vaccine = _vaccines[index];
final status = _getVaccineStatus(vaccine.nextDate);
final statusColor = _getStatusColor(status);

return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Dismissible(
                                key: ValueKey(
                                  '${vaccine.petName}-${vaccine.name}-${vaccine.date}-$index',
                                ),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 20),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.white,
                                  ),
                                ),
                                onDismissed: (_) async {
                                  await _deleteVaccine(index);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Aşı kaydı silindi'),
                                    ),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                     CircleAvatar(
  radius: 24,
  backgroundColor: statusColor.withOpacity(0.12),
  child: Icon(
    Icons.vaccines,
    color: statusColor,
  ),
),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              vaccine.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text('Yapılma tarihi: ${vaccine.date}'),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Tekrar sıklığı: ${vaccine.repeatMonths} ay',
                                            ),
                                            const SizedBox(height: 6),
                                            Container(
  padding: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 8,
  ),
  decoration: BoxDecoration(
    color: statusColor.withOpacity(0.10),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: statusColor.withOpacity(0.30)),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        _getStatusIcon(status),
        size: 18,
        color: statusColor,
      ),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          '$status • Sonraki tarih: ${vaccine.nextDate}',
          style: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  ),
),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}