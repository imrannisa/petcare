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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              blurRadius: 10,
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          const CircleAvatar(
              radius: 28,
              backgroundColor: Colors.teal,
              child: Icon(Icons.pets, color: Colors.white)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(lastPetName,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                const Text("Son eklenen evcil hayvan",
                    style: TextStyle(color: Colors.grey))
              ])),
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
            _buildLastPetCard(),
            const SizedBox(height: 20),
            _buildProfileCard(),
            const SizedBox(height: 20),
            const Text("Hızlı Erişim",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            _buildQuickAccessGrid(),
            const SizedBox(height: 20),
            _buildVaccineTimeline(),
            const SizedBox(height: 20),
            const UpcomingVaccinesCard(),
          ],
        ),
      ),
    );
  }
}