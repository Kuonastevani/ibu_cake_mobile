import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SoftHighlightCard(
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.name ?? 'Pengguna',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  StatusPillBadge(
                    text: user?.role == UserRole.owner
                        ? 'OWNER • ${user?.staffCode}'
                        : 'KASIR • ${user?.staffCode}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.store_outlined,
                        color: AppColors.primary),
                    title: const Text('Outlet'),
                    trailing: const Text('Rumah Ibu Cake - Utama',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.cloud_outlined,
                        color: AppColors.primary),
                    title: const Text('Status Server API'),
                    trailing: Text(
                      provider.backendOnline
                          ? 'Terhubung (MySQL)'
                          : 'Mode Lokal / Offline',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: provider.backendOnline
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () {
                provider.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari Akun'),
            ),
          ],
        ),
      ),
    );
  }
}
