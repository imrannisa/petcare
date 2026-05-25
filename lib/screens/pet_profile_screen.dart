import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/pet.dart';

class PetProfileScreen extends StatefulWidget {
  const PetProfileScreen({super.key});

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  File? _image;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  final List<String> petTypes = ['Kedi', 'Köpek'];
  String? selectedType;

  final List<String> colors = [
    'Beyaz',
    'Siyah',
    'Kahverengi',
    'Gri',
    'Sarı',
    'Turuncu',
    'Tekir',
    'Krem',
    'Çok Renkli',
  ];

  List<String> selectedColors = [];

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  void savePet() {
    final name = nameController.text.trim();
    final age = ageController.text.trim();

    if (name.isEmpty || selectedType == null || age.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen isim, tür ve yaş bilgilerini doldurun'),
        ),
      );
      return;
    }

    if (selectedColors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen en az bir renk seçin'),
        ),
      );
      return;
    }

    final pet = Pet(
      name: name,
      type: selectedType!,
      age: age,
      colors: selectedColors,
      imagePath: _image?.path,
    );

    Navigator.pop(context, pet);
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    super.dispose();
  }

  Widget _buildColorChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: colors.map((color) {
        final isSelected = selectedColors.contains(color);

        return FilterChip(
          label: Text(color),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                selectedColors.add(color);
              } else {
                selectedColors.remove(color);
              }
            });
          },
          selectedColor: Colors.teal.shade100,
          checkmarkColor: Colors.teal,
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evcil Hayvan Profili'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.teal.shade50,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    backgroundImage: _image != null ? FileImage(_image!) : null,
                    child: _image == null
                        ? const Icon(
                            Icons.camera_alt,
                            size: 40,
                            color: Colors.teal,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Center(
                child: Text(
                  'Fotoğraf eklemek için tıkla',
                  style: TextStyle(color: Colors.black54),
                ),
              ),

              const SizedBox(height: 24),

              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'İsim',
                  hintText: 'Örn: Nazlı',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: InputDecoration(
                  labelText: 'Tür',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: petTypes
                    .map(
                      (type) => DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedType = value;
                  });
                },
              ),

              const SizedBox(height: 14),

              TextField(
                controller: ageController,
                decoration: InputDecoration(
                  labelText: 'Yaş',
                  hintText: 'Örn: 2',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 20),

              const Text(
                'Hayvanın Renkleri',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _buildColorChips(),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: savePet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}