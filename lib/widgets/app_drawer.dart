import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/dashboard_screen.dart';
import '../screens/pet_list_screen.dart';
import '../screens/vaccine_screen.dart';
import '../screens/feeding_screen.dart';
import '../screens/exercise_screen.dart';
import '../screens/login_screen.dart';
import '../services/auth_storage.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Widget buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        leading: Icon(icon, color: Colors.teal),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final userName = user?.displayName ?? 'Kullanıcı';
    final userEmail = user?.email ?? AuthStorage.getLoggedInEmail() ?? '';
    final photo = user?.photoURL;

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  backgroundImage:
                      photo != null ? NetworkImage(photo) : null,
                  child: photo == null
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        userEmail,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          buildDrawerItem(
            context: context,
            icon: Icons.home,
            title: 'Ana Sayfa',
            page: const DashboardScreen(),
          ),
          buildDrawerItem(
            context: context,
            icon: Icons.pets,
            title: 'Evcil Hayvanlarım',
            page: const PetListScreen(),
          ),
          buildDrawerItem(
            context: context,
            icon: Icons.vaccines,
            title: 'Aşı Takibi',
            page: const VaccineScreen(),
          ),
          buildDrawerItem(
            context: context,
            icon: Icons.restaurant,
            title: 'Beslenme',
            page: const FeedingScreen(),
          ),
          buildDrawerItem(
            context: context,
            icon: Icons.directions_run,
            title: 'Egzersiz',
            page: const ExerciseScreen(),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Çıkış Yap',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              onTap: () async {
                await AuthStorage.logout();
                await AuthService.signOut();

                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
            ),
          ),

          const Spacer(),

          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              children: [
                Divider(
                  thickness: 1,
                  indent: 20,
                  endIndent: 20,
                  color: Colors.grey.shade300,
                ),
                const SizedBox(height: 8),
                Text(
                  'PETCARE v1.0',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}