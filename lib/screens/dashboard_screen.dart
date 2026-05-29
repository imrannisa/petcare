import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/app_drawer.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/upcoming_vaccines_card.dart';
import '../widgets/overdue_vaccines_banner.dart';

import '../services/pet_storage.dart';
import '../services/vaccine_storage.dart';
import '../services/feeding_storage.dart';
import '../services/auth_storage.dart';
import '../services/auth_service.dart';

import 'vaccine_screen.dart';
import 'feeding_screen.dart';
import 'pet_list_screen.dart';
import 'exercise_screen.dart';
import 'login_screen.dart';
import 'ai_detection_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int petCount = 0;
  int vaccineCount = 0;
  int feedingCount = 0;
  String lastPetName = '-';

  String welcomeName = 'Kullanıcı';
  String userEmail = '';
  String? userPhotoUrl;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
    loadUserInfo();
  }

  void loadUserInfo() {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    String name = firebaseUser?.displayName?.trim() ?? '';
    final email = firebaseUser?.email ?? AuthStorage.getLoggedInEmail() ?? '';
    final photo = firebaseUser?.photoURL;

    if (name.isEmpty && email.contains('@')) {
      name = email.split('@').first;
    }

    if (name.isEmpty) {
      name = 'Kullanıcı';
    }

    setState(() {
      welcomeName = name;
      userEmail = email;
      userPhotoUrl = photo;
    });
  }

  Future<void> _logout() async {
    await AuthStorage.logout();
    await AuthService.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void loadDashboardData() {
    final pets = PetStorage.getPets();

    int totalVaccines = 0;
    int totalFeedingPlans = 0;

    for (final pet in pets) {
      final petVaccines = VaccineStorage.getVaccinesByPet(pet.name);
      final petFeedingPlans = FeedingStorage.getFeedingPlansByPet(pet.name);

      totalVaccines += petVaccines.length;
      totalFeedingPlans += petFeedingPlans.length;
    }

    setState(() {
      petCount = pets.length;
      vaccineCount = totalVaccines;
      feedingCount = totalFeedingPlans;
      lastPetName = pets.isNotEmpty ? pets.first.name : '-';
    });
  }

  // WELCOME BANNER
  Widget _buildWelcomeBanner() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFF00C9A7), Color(0xFF00B4D8)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hoş geldin $welcomeName 🐾",
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Evcil hayvanlarının bakımını kolayca takip et.",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const Icon(Icons.pets, color: Colors.white, size: 40)
        ],
      ),
    );
  }

  // STATS
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _statCard(Icons.pets, "Hayvan", petCount)),
        const SizedBox(width: 10),
        Expanded(child: _statCard(Icons.vaccines, "Aşı", vaccineCount)),
        const SizedBox(width: 10),
        Expanded(child: _statCard(Icons.restaurant, "Beslenme", feedingCount)),
      ],
    );
  }

  Widget _statCard(IconData icon, String title, int value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              blurRadius: 12,
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.teal),
          const SizedBox(height: 6),
          Text("$value",
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          Text(title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12))
        ],
      ),
    );
  }

  // PROFILE
  Widget _buildProfileCard() {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: Colors.teal.shade100,
          backgroundImage:
              userPhotoUrl != null ? NetworkImage(userPhotoUrl!) : null,
          child:
              userPhotoUrl == null ? const Icon(Icons.person, color: Colors.teal) : null,
        ),
        title: Text(welcomeName,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(userEmail),
      ),
    );
  }

  // LAST PET
  Widget _buildLastPetCard() {
  if (lastPetName == '-') return const SizedBox();

  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      boxShadow: [
        BoxShadow(
          blurRadius: 12,
          color: Colors.black.withOpacity(0.05),
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.teal,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(
            Icons.pets,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Son Eklenen Evcil Hayvan",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                lastPetName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.chevron_right,
          color: Colors.teal,
        ),
      ],
    ),
  );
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

Widget _buildTodayCareTasks() {
  final pets = PetStorage.getPets();
  final allVaccines = VaccineStorage.getAllVaccines();

  final List<Map<String, dynamic>> tasks = [];

  for (final pet in pets) {
    tasks.add({
      'icon': Icons.restaurant,
      'title': '${pet.name} için beslenme kontrolü',
      'subtitle': 'Mama ve su kabını kontrol et.',
      'color': Colors.teal,
    });

    if (pet.type.toLowerCase().contains('köpek') ||
        pet.type.toLowerCase().contains('kopek')) {
      tasks.add({
        'icon': Icons.directions_run,
        'title': '${pet.name} için egzersiz zamanı',
        'subtitle': '${pet.breed.isNotEmpty ? pet.breed : pet.type} için günlük yürüyüş veya oyun önerilir.',
        'color': Colors.orange,
      });
    }

    if (pet.type.toLowerCase().contains('kedi')) {
      tasks.add({
        'icon': Icons.cleaning_services,
        'title': '${pet.name} için temizlik kontrolü',
        'subtitle': 'Kum kabı, tüy bakımı ve su kabı kontrol edilebilir.',
        'color': Colors.purple,
      });
    }
  }

  for (final vaccine in allVaccines) {
    final nextDate = _parseDate(vaccine.nextDate);

    if (nextDate == null) continue;

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final nextOnly = DateTime(nextDate.year, nextDate.month, nextDate.day);

    final difference = nextOnly.difference(todayOnly).inDays;

    if (difference < 0) {
      tasks.insert(0, {
        'icon': Icons.warning_amber_rounded,
        'title': '${vaccine.petName} için ${vaccine.name} gecikti',
        'subtitle': 'Sonraki tarih: ${vaccine.nextDate}',
        'color': Colors.red,
      });
    } else if (difference <= 7) {
      tasks.insert(0, {
        'icon': Icons.notifications_active,
        'title': '${vaccine.petName} için ${vaccine.name} yaklaşıyor',
        'subtitle': 'Sonraki tarih: ${vaccine.nextDate}',
        'color': Colors.orange,
      });
    }
  }

  if (tasks.isEmpty) {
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
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.teal.shade50,
            child: const Icon(Icons.check_circle, color: Colors.teal),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Bugün için bakım görevi bulunmuyor.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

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
        Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.teal.shade50,
              child: const Icon(Icons.task_alt, color: Colors.teal),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Bugünkü Bakım Görevleri',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...tasks.take(5).map((task) {
          final color = task['color'] as Color;

          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.18)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(
                    task['icon'] as IconData,
                    size: 18,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task['title'] as String,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        task['subtitle'] as String,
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
        }).toList(),
      ],
    ),
  );
}

  // VACCINE TIMELINE
  Widget _buildVaccineTimeline() {
    final pets = PetStorage.getPets();
    List<Map<String, dynamic>> upcoming = [];

    for (final pet in pets) {
      final vaccines = VaccineStorage.getVaccinesByPet(pet.name);

      for (final v in vaccines) {
        upcoming.add({
          "pet": pet.name,
          "vaccine": v.name,
          "date": v.date,
        });
      }
    }

    if (upcoming.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Yaklaşan Aşılar",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...upcoming.take(3).map((item) {
            return ListTile(
              leading: const Icon(Icons.vaccines, color: Colors.teal),
              title: Text("${item["pet"]} - ${item["vaccine"]}"),
              subtitle: Text(item["date"]),
            );
          }).toList(),
        ],
      ),
    );
  }

  // QUICK ACCESS
  Widget _buildQuickAccessGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.3,
      children: [
        DashboardCard(
          icon: Icons.pets,
          title: "Evcil Hayvanlarım",
          onTap: () async {
            await Navigator.push(
                context, MaterialPageRoute(builder: (_) => const PetListScreen()));
            loadDashboardData();
          },
        ),
        DashboardCard(
  icon: Icons.psychology,
  title: "AI Cins Tahmini",
  onTap: () async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AIDetectionScreen()),
    );
  },
),
        DashboardCard(
          icon: Icons.vaccines,
          title: "Aşı Takibi",
          onTap: () async {
            await Navigator.push(
                context, MaterialPageRoute(builder: (_) => const VaccineScreen()));
            loadDashboardData();
          },
        ),
        DashboardCard(
          icon: Icons.restaurant,
          title: "Beslenme",
          onTap: () async {
            await Navigator.push(
                context, MaterialPageRoute(builder: (_) => const FeedingScreen()));
          },
        ),
        DashboardCard(
          icon: Icons.directions_run,
          title: "Egzersiz",
          onTap: () async {
            await Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ExerciseScreen()));
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("PETCARE"),
        actions: [IconButton(icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: () async {
          loadDashboardData();
          loadUserInfo();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
  _buildWelcomeBanner(),

  const SizedBox(height: 20),

  const OverdueVaccinesBanner(),

  const SizedBox(height: 20),

  _buildStatsRow(),

  const SizedBox(height: 20),

  const Text(
    "Hızlı Erişim",
    style: TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 18,
    ),
  ),

  const SizedBox(height: 12),

  _buildQuickAccessGrid(),

  const SizedBox(height: 20),

  _buildTodayCareTasks(),

  const SizedBox(height: 20),

  _buildLastPetCard(),

  const SizedBox(height: 20),

  const UpcomingVaccinesCard(),
],
        ),
      ),
    );
  }
}