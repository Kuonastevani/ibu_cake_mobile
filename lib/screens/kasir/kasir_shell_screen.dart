import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/brand_header.dart';
import '../shared/product_stock_screen.dart';
import '../shared/profile_screen.dart';
import 'calculator_screen.dart';
import 'kasir_expense_screen.dart';
import 'kasir_pos_screen.dart';
import 'kasir_transaction_history_screen.dart';
import 'operational_session_screen.dart';

class KasirShellScreen extends StatefulWidget {
  const KasirShellScreen({super.key});

  @override
  State<KasirShellScreen> createState() => _KasirShellScreenState();
}

class _KasirShellScreenState extends State<KasirShellScreen> {
  int _tabIndex = 0;

  void _openKasirMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Menu Operasional Kasir',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              _menuTile(
                icon: Icons.lock_clock_outlined,
                title: 'Sesi Operasional Harian',
                subtitle: 'Buka sesi pagi, cek saldo kas, & tutup sesi sore',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OperationalSessionScreen()));
                },
              ),
              _menuTile(
                icon: Icons.bakery_dining_outlined,
                title: 'Kelola Produk',
                subtitle: 'Tambah, ubah harga, foto, & hapus katalog kue',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const ProductStockScreen(initialTab: 0)));
                },
              ),
              _menuTile(
                icon: Icons.inventory_outlined,
                title: 'Kelola Stok & Riwayat Stok',
                subtitle: 'Tambah/kurangi stok tersedia & lihat mutasi',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const ProductStockScreen(initialTab: 1)));
                },
              ),
              _menuTile(
                icon: Icons.receipt_long_outlined,
                title: 'Riwayat Transaksi Kasir',
                subtitle: 'Lihat seluruh transaksi penjualan yang dicatat',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const KasirTransactionHistoryScreen()));
                },
              ),
              _menuTile(
                icon: Icons.calculate_outlined,
                title: 'Kalkulator Umum & Kembalian',
                subtitle: 'Hitung cepat operasional & uang kembalian',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              const CalculatorScreen(isChangeMode: false)));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          BrandAppBar(
            subtitle: 'Kasir Counter',
            onMenuTap: _openKasirMenu,
            onProfileTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            bottomSwitcher: DualPillSwitcher(
              leftLabel: 'Pemasukan',
              leftIcon: Icons.point_of_sale_rounded,
              rightLabel: 'Pengeluaran',
              rightIcon: Icons.receipt_long_rounded,
              selectedIndex: _tabIndex,
              onChanged: (idx) => setState(() => _tabIndex = idx),
            ),
          ),
          Expanded(
            child: _tabIndex == 0
                ? const KasirPosScreen()
                : const KasirExpenseScreen(),
          ),
        ],
      ),
    );
  }
}
