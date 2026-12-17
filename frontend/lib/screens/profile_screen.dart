import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'login_screen.dart';

import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Data pengguna dari Laravel (GET /api/me atau POST /api/login).
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Profil Saya',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.person, size: 55, color: Colors.white),
            ),

            const SizedBox(height: 16),

            Text(
              user?.name ?? 'Pengguna TemuBalik',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              user?.email ?? '-',
              style: const TextStyle(color: AppColors.textSecondary),
            ),

            const SizedBox(height: 30),

            _profileMenu(
              icon: Icons.info_outline,
              title: 'Tentang TemuBalik',
              subtitle: 'Informasi aplikasi',
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'TemuBalik',
                  applicationVersion: '1.0.0',
                  applicationLegalese: 'Aplikasi Lost & Found Kampus',
                );
              },
            ),

            const SizedBox(height: 12),

            _profileMenu(
              icon: Icons.help_outline,
              title: 'Bantuan',
              subtitle: 'Informasi penggunaan aplikasi',
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Bantuan'),
                    content: const Text(
                      'Gunakan TemuBalik untuk membuat dan mencari '
                      'laporan barang hilang maupun ditemukan di kampus.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Mengerti'),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            _profileMenu(
              icon: Icons.logout,
              title: 'Keluar',
              subtitle: 'Keluar dari akun TemuBalik',
              iconColor: AppColors.lost,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Keluar Akun'),
                    content: const Text('Apakah kamu yakin ingin keluar?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                        },
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(dialogContext);

                          // POST /api/logout lalu hapus token lokal.
                          await context.read<AuthProvider>().logout();

                          if (!context.mounted) return;

                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text(
                          'Keluar',
                          style: TextStyle(color: AppColors.lost),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileMenu({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
  }) {
    return Card(
      elevation: 0,
      color: AppColors.surface,
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 28),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
