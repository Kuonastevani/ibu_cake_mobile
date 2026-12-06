import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<dynamic> _accounts = [];
  bool _loadingAccounts = false;
  int _secretTapCount = 0;
  DateTime? _lastTapTime;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<AppProvider>().isOwner) {
        _loadAccounts();
      }
    });
  }

  Future<void> _loadAccounts() async {
    setState(() => _loadingAccounts = true);
    try {
      final list = await context.read<AppProvider>().fetchManagedUsers();
      if (mounted) {
        setState(() {
          _accounts = list;
          _loadingAccounts = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingAccounts = false);
    }
  }

  void _handleAvatarSecretTap() {
    if (!context.read<AppProvider>().isOwner) return;
    final now = DateTime.now();
    if (_lastTapTime == null ||
        now.difference(_lastTapTime!) > const Duration(seconds: 2)) {
      _secretTapCount = 1;
    } else {
      _secretTapCount++;
    }
    _lastTapTime = now;

    if (_secretTapCount >= 5) {
      _secretTapCount = 0;
      _showHiddenResetDialog();
    }
  }

  Future<void> _showHiddenResetDialog() async {
    final passCtrl = TextEditingController();
    bool obscure = true;
    bool isResetting = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.cleaning_services_rounded, color: AppColors.danger),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Reset Data Uji Coba',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tindakan ini akan menghapus seluruh data transaksi, sesi kasir, pengeluaran, mutasi kas/bank, mutasi stok, dan log aktivitas menjadi 0.\n\nDaftar produk/kue dan akun pengguna tetap dipertahankan.',
                style: TextStyle(fontSize: 12.5, height: 1.4),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: passCtrl,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password Owner *',
                  hintText: 'Masukkan password Owner',
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () =>
                        setDialogState(() => obscure = !obscure),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isResetting ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: isResetting
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      setDialogState(() => isResetting = true);
                      final err = await context
                          .read<AppProvider>()
                          .resetTestData(passCtrl.text);
                      if (!ctx.mounted) return;
                      if (err != null) {
                        setDialogState(() => isResetting = false);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(err),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      } else {
                        Navigator.pop(ctx);
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Data uji coba berhasil dibersihkan ke 0. Aplikasi siap digunakan!'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
              child: Text(isResetting ? 'Membersihkan...' : 'Reset ke 0'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditAccountDialog({
    required int userId,
    required String currentName,
    required String staffCode,
    required String role,
  }) async {
    final nameCtrl = TextEditingController(text: currentName);
    final passCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscure = true;
    bool isSaving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Edit Akun ${role.toUpperCase()}',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kode Staff: $staffCode',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tampilan *',
                    hintText: 'Contoh: Ibu Rina',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: passCtrl,
                  obscureText: obscure,
                  decoration: InputDecoration(
                    labelText: 'Password Baru (Opsional)',
                    hintText: 'Kosongkan jika tidak ganti password',
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setDialogState(() => obscure = !obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: confirmCtrl,
                  obscureText: obscure,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi Password Baru',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      final newName = nameCtrl.text.trim();
                      final p1 = passCtrl.text.trim();
                      final p2 = confirmCtrl.text.trim();
                      final messenger = ScaffoldMessenger.of(context);

                      if (newName.isEmpty) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Nama tampilan wajib diisi.'),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                        return;
                      }
                      if (p1.isNotEmpty && p1.length < 4) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Password baru minimal 4 karakter.'),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                        return;
                      }
                      if (p1 != p2) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('Konfirmasi password tidak cocok.'),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                        return;
                      }

                      setDialogState(() => isSaving = true);
                      final err = await context
                          .read<AppProvider>()
                          .updateAccountProfile(
                            targetUserId: userId,
                            newName: newName,
                            newPassword: p1,
                          );
                      if (!ctx.mounted) return;
                      if (err != null) {
                        setDialogState(() => isSaving = false);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(err),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      } else {
                        Navigator.pop(ctx);
                        await _loadAccounts();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                                'Data akun $newName berhasil disimpan.'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    },
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;

    final List<dynamic> displayAccounts = _accounts.isNotEmpty
        ? _accounts
        : (user != null
            ? [
                {
                  'id': user.id,
                  'staff_code': user.staffCode,
                  'name': user.name,
                  'role': user.role.name,
                }
              ]
            : []);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SoftHighlightCard(
            child: Column(
              children: [
                GestureDetector(
                  onTap: _handleAvatarSecretTap,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: Colors.white, size: 36),
                  ),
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
                const ListTile(
                  leading: Icon(Icons.store_outlined,
                      color: AppColors.primary),
                  title: Text('Outlet'),
                  trailing: Text('Rumah Ibu Cake - Utama',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                const Divider(height: 1),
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
          if (provider.isOwner) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kelola Akun Owner & Kasir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                IconButton(
                  tooltip: 'Muat Ulang Daftar Akun',
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  onPressed: _loadAccounts,
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Hanya Owner yang dapat mengganti nama tampilan maupun password akun Owner dan Kasir.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            if (_loadingAccounts)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Card(
                child: Column(
                  children: List.generate(displayAccounts.length, (i) {
                    final acc =
                        Map<String, dynamic>.from(displayAccounts[i] as Map);
                    final accRole = (acc['role'] ?? '').toString();
                    final isOwnerAcc = accRole == 'owner';
                    return Column(
                      children: [
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isOwnerAcc
                                ? AppColors.primaryLight
                                : AppColors.surfaceSoft,
                            child: Icon(
                              isOwnerAcc
                                  ? Icons.admin_panel_settings_outlined
                                  : Icons.point_of_sale_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            '${acc['name']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${acc['staff_code']} • ${accRole.toUpperCase()}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              minimumSize: const Size(0, 34),
                            ),
                            onPressed: () => _showEditAccountDialog(
                              userId: int.tryParse('${acc['id']}') ?? 0,
                              currentName: '${acc['name']}',
                              staffCode: '${acc['staff_code']}',
                              role: accRole,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
          ],
          const SizedBox(height: 28),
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
    );
  }
}
