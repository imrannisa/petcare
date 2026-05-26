import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'pet_profile_screen.dart';

import '../services/breed_classifier_service.dart';
import '../services/breed_care_recommendation_service.dart';
import '../services/pet_storage.dart';

class AIDetectionScreen extends StatefulWidget {
  const AIDetectionScreen({super.key});

  @override
  State<AIDetectionScreen> createState() => _AIDetectionScreenState();
}

class _AIDetectionScreenState extends State<AIDetectionScreen> {
  final BreedClassifierService _classifierService = BreedClassifierService();

  XFile? _selectedImage;

  bool _isModelLoading = true;
  bool _isPredicting = false;

  String _result = 'Model yükleniyor...';
  double _confidence = 0.0;
  BreedCareRecommendation? _recommendation;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      await _classifierService.loadModel();

      if (!mounted) return;

      setState(() {
        _isModelLoading = false;
        _result = 'Model yüklendi. Fotoğraf seçebilirsin.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isModelLoading = false;
        _result = 'Model yüklenirken hata oluştu: $e';
      });

      print('MODEL LOAD ERROR: $e');
    }
  }

  Future<void> _pickImageAndPredict() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (picked == null) return;

      setState(() {
        _selectedImage = picked;
        _isPredicting = true;
        _result = 'Fotoğraf analiz ediliyor...';
        _confidence = 0.0;
        _recommendation = null;
      });

      final prediction = await _classifierService.predictImage(picked);

      if (!mounted) return;

      setState(() {
        _isPredicting = false;
        _result = prediction.label;
        _confidence = prediction.confidence;
        _recommendation =
            BreedCareRecommendationService.getRecommendation(prediction.label);
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isPredicting = false;
        _result = 'Tahmin yapılırken hata oluştu: $e';
        _confidence = 0.0;
        _recommendation = null;
      });

      print('PREDICTION ERROR: $e');
    }
  }
Future<void> _savePredictionToProfile() async {
  final pet = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => PetProfileScreen(
        initialType: 'Köpek',
        initialBreed: _result,
        initialImagePath: _selectedImage?.path,
      ),
    ),
  );

  if (!mounted) return;

  if (pet != null) {
    await PetStorage.addPet(pet);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('AI sonucu evcil hayvan profiline kaydedildi.'),
      ),
    );
  }
}
  Future<Widget> _buildSelectedImage() async {
    if (_selectedImage == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 70,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Henüz fotoğraf seçilmedi',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 16,
            ),
          ),
        ],
      );
    }

    final bytes = await _selectedImage!.readAsBytes();

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.memory(
        bytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Color _getConfidenceColor() {
    if (_confidence >= 90) return Colors.green;
    if (_confidence >= 70) return Colors.teal;
    if (_confidence >= 50) return Colors.orange;
    return Colors.red;
  }

  Widget _buildCareRecommendationCard(BreedCareRecommendation recommendation) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${recommendation.breed} için Bakım Önerileri',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _recommendationItem(
            icon: Icons.directions_run,
            title: 'Egzersiz',
            text: recommendation.exercise,
          ),
          _recommendationItem(
            icon: Icons.restaurant,
            title: 'Beslenme',
            text: recommendation.nutrition,
          ),
          _recommendationItem(
            icon: Icons.brush,
            title: 'Tüy Bakımı',
            text: recommendation.grooming,
          ),
          _recommendationItem(
            icon: Icons.medical_services,
            title: 'Sağlık Takibi',
            text: recommendation.health,
          ),
        ],
      ),
    );
  }

  Widget _recommendationItem({
    required IconData icon,
    required String title,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.teal.shade50,
            child: Icon(icon, size: 18, color: Colors.teal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  text,
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _classifierService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasPrediction = !_isModelLoading &&
        !_isPredicting &&
        !_result.contains('hata') &&
        _result != 'Model yüklendi. Fotoğraf seçebilirsin.';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('AI Cins Tahmini'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF00C9A7), Color(0xFF00B4D8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Köpek Cinsi Tahmini 🐶',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Galeriden bir köpek fotoğrafı seç. Yapay zekâ modeli fotoğrafı analiz ederek tahmini köpek cinsini ve güven oranını gösterir.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            height: 280,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black.withOpacity(0.04),
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: FutureBuilder<Widget>(
              future: _buildSelectedImage(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                return snapshot.data ??
                    const Center(child: Text('Fotoğraf yüklenemedi.'));
              },
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _isModelLoading || _isPredicting
                ? null
                : _pickImageAndPredict,
            icon: const Icon(Icons.photo_library),
            label: Text(
              _isModelLoading
                  ? 'Model yükleniyor...'
                  : _isPredicting
                      ? 'Analiz ediliyor...'
                      : 'Fotoğraf Seç ve Tahmin Et',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  blurRadius: 10,
                  color: Colors.black.withOpacity(0.04),
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tahmin Sonucu',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                if (_isModelLoading || _isPredicting)
                  const LinearProgressIndicator(),

                if (_isModelLoading || _isPredicting)
                  const SizedBox(height: 14),

                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: hasPrediction
                          ? Colors.teal.shade100
                          : Colors.grey.shade200,
                      child: Icon(
                        hasPrediction
                            ? Icons.psychology
                            : Icons.info_outline,
                        color: hasPrediction ? Colors.teal : Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _result,
                        style: TextStyle(
                          fontSize: hasPrediction ? 22 : 16,
                          fontWeight: hasPrediction
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: hasPrediction
                              ? Colors.teal
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text(
                  'Güven oranı: ${_confidence.toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: (_confidence / 100).clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: Colors.grey.shade200,
                    color: _getConfidenceColor(),
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.teal.shade100),
                  ),
                  child: const Text(
                    'Not: Tahmin sonucu yapay zekâ modelinden üretilir. Daha doğru sonuç için köpeğin net ve yakın çekilmiş fotoğrafını seç.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.teal,
                    ),
                  ),
                ),
                if (hasPrediction) ...[
  const SizedBox(height: 14),
  SizedBox(
    width: double.infinity,
    height: 48,
    child: ElevatedButton.icon(
      onPressed: _savePredictionToProfile,
      icon: const Icon(Icons.pets),
      label: const Text('Bu Sonucu Profile Kaydet'),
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
              ],
            ),
          ),

          if (hasPrediction && _recommendation != null) ...[
            const SizedBox(height: 20),
            _buildCareRecommendationCard(_recommendation!),
          ],
        ],
      ),
    );
  }
}