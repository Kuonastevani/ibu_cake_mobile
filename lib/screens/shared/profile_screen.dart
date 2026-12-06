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
          backgroundColor: AppColors.surface,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
          contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.cleaning_services_rounded,
                    color: AppColors.danger, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reset Data Uji Coba',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Mode Pemeliharaan Sistem',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'Seluruh data transaksi, sesi kasir, pengeluaran, mutasi kas/bank, mutasi stok, dan log aktivitas akan dibersihkan ke 0.\n\nDaftar produk/kue dan akun pengguna tetap aman tersimpan.',
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: passCtrl,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password Owner *',
                  hintText: 'Masukkan password Owner',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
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

  Future<void> _showEditAccountSheet({
    required int userId,
    required String currentName,
    required String staffCode,
    required String role,
  }) async {
    final nameCtrl = TextEditingController(text: currentName);
    final oldPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool changePassword = false;
    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConf = true;
    bool isSaving = false;
    String? inlineError;

    final isOwnerAcc = role == 'owner';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // DRAG HANDLE
                  Center(
                    child: Container(
                      width: 42,
                      height: 4.5,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  // HEADER & CLOSE BUTTON
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: isOwnerAcc
                              ? AppColors.primaryLight
                              : AppColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isOwnerAcc
                              ? Icons.admin_panel_settings_rounded
                              : Icons.point_of_sale_rounded,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengaturan Akun ${role.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Kode Staff: $staffCode',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed:
                            isSaving ? null : () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceSoft,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // INLINE ERROR BANNER
                  if (inlineError != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.danger.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline_rounded,
                              color: AppColors.danger, size: 19),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              inlineError!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // SECTION 1: IDENTITAS AKUN
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'IDENTITAS TAMPILAN',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: nameCtrl,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.surface,
                            labelText: 'Nama Tampilan *',
                            hintText: 'Contoh: Ibu Rina',
                            prefixIcon:
                                const Icon(Icons.badge_outlined, size: 20),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // SECTION 2: KEAMANAN PASSWORD (COLLAPSIBLE TOGGLE)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: changePassword
                            ? AppColors.primary.withValues(alpha: 0.45)
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.shield_outlined,
                                  color: AppColors.primary, size: 19),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ganti Password Akun',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Wajib verifikasi password lama',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: changePassword,
                              activeThumbColor: AppColors.primary,
                              onChanged: isSaving
                                  ? null
                                  : (val) {
                                      setSheetState(() {
                                        changePassword = val;
                                        inlineError = null;
                                        if (!val) {
                                          oldPassCtrl.clear();
                                          newPassCtrl.clear();
                                          confirmCtrl.clear();
                                        }
                                      });
                                    },
                            ),
                          ],
                        ),
                        if (changePassword) ...[
                          const Divider(height: 22),
                          TextField(
                            controller: oldPassCtrl,
                            obscureText: obscureOld,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.surface,
                              labelText: 'Password Lama *',
                              hintText: 'Masukkan password saat ini',
                              prefixIcon: const Icon(
                                  Icons.lock_clock_outlined,
                                  size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscureOld
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onPressed: () => setSheetState(
                                    () => obscureOld = !obscureOld),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: newPassCtrl,
                            obscureText: obscureNew,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.surface,
                              labelText: 'Password Baru *',
                              hintText: 'Minimal 4 karakter',
                              prefixIcon: const Icon(
                                  Icons.lock_outline_rounded,
                                  size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscureNew
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onPressed: () => setSheetState(
                                    () => obscureNew = !obscureNew),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: confirmCtrl,
                            obscureText: obscureConf,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.surface,
                              labelText: 'Konfirmasi Password Baru *',
                              hintText: 'Ketik ulang password baru',
                              prefixIcon: const Icon(
                                  Icons.verified_user_outlined,
                                  size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  obscureConf
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                                onPressed: () => setSheetState(
                                    () => obscureConf = !obscureConf),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ACTION BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed:
                              isSaving ? null : () => Navigator.pop(ctx),
                          child: const Text(
                            'Batal',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          onPressed: isSaving
                              ? null
                              : () async {
                                  final newName = nameCtrl.text.trim();
                                  final oldP = oldPassCtrl.text.trim();
                                  final newP = newPassCtrl.text.trim();
                                  final confP = confirmCtrl.text.trim();
                                  final messenger =
                                      ScaffoldMessenger.of(context);

                                  if (newName.isEmpty) {
                                    setSheetState(() => inlineError =
                                        'Nama tampilan wajib diisi.');
                                    return;
                                  }

                                  if (changePassword) {
                                    if (oldP.isEmpty) {
                                      setSheetState(() => inlineError =
                                          'Masukkan password lama terlebih dahulu.');
                                      return;
                                    }
                                    if (newP.isEmpty) {
                                      setSheetState(() => inlineError =
                                          'Masukkan password baru yang diinginkan.');
                                      return;
                                    }
                                    if (newP.length < 4) {
                                      setSheetState(() => inlineError =
                                          'Password baru minimal 4 karakter.');
                                      return;
                                    }
                                    if (oldP == newP) {
                                      setSheetState(() => inlineError =
                                          'Password baru harus berbeda dari password lama.');
                                      return;
                                    }
                                    if (newP != confP) {
                                      setSheetState(() => inlineError =
                                          'Konfirmasi password baru tidak cocok.');
                                      return;
                                    }
                                  }

                                  setSheetState(() {
                                    inlineError = null;
                                    isSaving = true;
                                  });

                                  final err = await context
                                      .read<AppProvider>()
                                      .updateAccountProfile(
                                        targetUserId: userId,
                                        newName: newName,
                                        oldPassword:
                                            changePassword ? oldP : '',
                                        newPassword:
                                            changePassword ? newP : '',
                                      );

                                  if (!ctx.mounted) return;
                                  if (err != null) {
                                    setSheetState(() {
                                      isSaving = false;
                                      inlineError = err;
                                    });
                                  } else {
                                    Navigator.pop(ctx);
                                    await _loadAccounts();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Data akun $newName berhasil diperbarui.'),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                },
                          icon: const Icon(Icons.check_rounded, size: 19),
                          label: Text(
                            isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;
    final isOwner = user?.role == UserRole.owner;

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
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // HERO PROFILE CARD
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _handleAvatarSecretTap,
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryLight,
                        width: 4,
                      ),
                    ),
                    child: Icon(
                      isOwner
                          ? Icons.admin_panel_settings_rounded
                          : Icons.point_of_sale_rounded,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  user?.name ?? 'Pengguna',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                StatusPillBadge(
                  text: isOwner
                      ? 'OWNER • ${user?.staffCode ?? '-'}'
                      : 'KASIR • ${user?.staffCode ?? '-'}',
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isOwner
                        ? 'Akses penuh manajemen toko, laporan & akun'
                        : 'Akses operasional kasir & transaksi harian',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // INFORMASI OUTLET & SISTEM
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'Informasi Outlet & Sistem',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildInfoRow(
                  icon: Icons.storefront_rounded,
                  iconBg: AppColors.primaryLight,
                  iconColor: AppColors.primary,
                  label: 'Nama Outlet',
                  value: 'Rumah Ibu Cake - Utama',
                ),
                const Divider(height: 1, indent: 68),
                _buildInfoRow(
                  icon: Icons.cloud_done_rounded,
                  iconBg: provider.backendOnline
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.warning.withValues(alpha: 0.15),
                  iconColor: provider.backendOnline
                      ? AppColors.success
                      : AppColors.warning,
                  label: 'Koneksi Database',
                  value: provider.backendOnline
                      ? 'Terhubung (MySQL)'
                      : 'Mode Offline',
                  valueColor: provider.backendOnline
                      ? AppColors.success
                      : AppColors.warning,
                ),
              ],
            ),
          ),

          // KELOLA AKUN OWNER & KASIR
          if (provider.isOwner) ...[
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kelola Akun Pengguna',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Ubah nama tampilan atau password dengan verifikasi password lama.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Segarkan Akun',
                  onPressed: _loadAccounts,
                  icon: const Icon(Icons.refresh_rounded,
                      size: 20, color: AppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_loadingAccounts)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              Column(
                children: List.generate(displayAccounts.length, (i) {
                  final acc =
                      Map<String, dynamic>.from(displayAccounts[i] as Map);
                  final accRole = (acc['role'] ?? '').toString();
                  final isOwnerAcc = accRole == 'owner';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isOwnerAcc
                                ? AppColors.primaryLight
                                : AppColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            isOwnerAcc
                                ? Icons.admin_panel_settings_rounded
                                : Icons.point_of_sale_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${acc['name']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isOwnerAcc
                                          ? AppColors.primaryLight
                                          : AppColors.surfaceSoft,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      accRole.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${acc['staff_code']}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            minimumSize: const Size(0, 36),
                          ),
                          onPressed: () => _showEditAccountSheet(
                            userId: int.tryParse('${acc['id']}') ?? 0,
                            currentName: '${acc['name']}',
                            staffCode: '${acc['staff_code']}',
                            role: accRole,
                          ),
                          icon: const Icon(Icons.edit_rounded, size: 15),
                          label: const Text(
                            'Ubah',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
          ],

          const SizedBox(height: 24),

          // TOMBOL KELUAR
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                provider.logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Keluar dari Akun',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
