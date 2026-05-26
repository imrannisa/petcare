import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/pet.dart';

class PetProfileScreen extends StatefulWidget {
  final String? initialType;
  final String? initialBreed;
  final String? initialImagePath;

  const PetProfileScreen({
    super.key,
    this.initialType,
    this.initialBreed,
    this.initialImagePath,
  });

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  File? _image;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController breedController = TextEditingController();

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

  @override
  void initState() {
    super.initState();

    selectedType = widget.initialType;
    breedController.text = widget.initialBreed ?? '';

    if (widget.initialImagePath != null && widget.initialImagePath!.isNotEmpty) {
      _image = File(widget.initialImagePath!);
    }
  }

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
    final breed = breedController.text.trim();

    if (name.isEmpty || selectedType == null || breed.isEmpty || age.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen isim, tür, cins ve yaş bilgilerini doldurun'),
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
      breed: breed,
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
    breedController.dispose();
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

  Widget _buildAiInfoCard() {
    if (widget.initialBreed == null || widget.initialBreed!.isEmpty) {
      return const SizedBox();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.teal.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.teal.shade50,
            child: const Icon(Icons.psychology, color: Colors.teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'AI tahmin sonucu profile aktarıldı: ${widget.initialBreed}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.teal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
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
              _buildAiInfoCard(),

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
                controller: breedController,
                decoration: InputDecoration(
                  labelText: 'Cins',
                  hintText: 'Örn: Toy Terrier',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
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
                child: ElevatedButton.icon(
                  onPressed: savePet,
                  icon: const Icon(Icons.save),
                  label: const Text('Kaydet'),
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
      ),
    );
  }
}