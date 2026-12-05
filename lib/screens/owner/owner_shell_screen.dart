import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/brand_header.dart';
import '../shared/product_stock_screen.dart';
import '../shared/profile_screen.dart';
import 'owner_activity_log_screen.dart';
import 'owner_dashboard_screen.dart';
import 'owner_expense_detail_screen.dart';
import 'owner_finance_screen.dart';
import 'owner_profit_loss_screen.dart';
import 'owner_session_monitor_screen.dart';
import 'owner_transactions_screen.dart';

class OwnerShellScreen extends StatefulWidget {
  const OwnerShellScreen({super.key});

  @override
  State<OwnerShellScreen> createState() => _OwnerShellScreenState();
}

class _OwnerShellScreenState extends State<OwnerShellScreen> {
  int _tabIndex = 0;

  void _openOwnerMenu() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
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
              const Text('Menu Manajemen Owner',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              _menuTile(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Keuangan & Perpindahan Saldo',
                subtitle: 'Saldo Tunai vs Rekening, uang masuk/keluar, mutasi',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerFinanceScreen()));
                },
              ),
              _menuTile(
                icon: Icons.receipt_long_outlined,
                title: 'Rincian Pengeluaran & Foto Nota',
                subtitle: 'Verifikasi bukti pembelian bahan & operasional',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerExpenseDetailScreen()));
                },
              ),
              _menuTile(
                icon: Icons.point_of_sale_outlined,
                title: 'Semua Transaksi Penjualan',
                subtitle: 'Filter tanggal & metode pembayaran seluruh transaksi',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerTransactionsScreen()));
                },
              ),
              _menuTile(
                icon: Icons.bakery_dining_outlined,
                title: 'Kelola Produk & Stok',
                subtitle: 'CRUD katalog kue, harga, foto, & riwayat stok',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProductStockScreen()));
                },
              ),
              _menuTile(
                icon: Icons.lock_clock_outlined,
                title: 'Monitoring Sesi Operasional',
                subtitle: 'Cek selisih kas harian & buka kembali sesi',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerSessionMonitorScreen()));
                },
              ),
              _menuTile(
                icon: Icons.fact_check_outlined,
                title: 'Log Aktivitas Sistem',
                subtitle: 'Audit seluruh perubahan produk, harga, stok, & kasir',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const OwnerActivityLogScreen()));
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
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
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
            subtitle: 'Portal Pemilik',
            onMenuTap: _openOwnerMenu,
            onProfileTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
            bottomSwitcher: DualPillSwitcher(
              leftLabel: 'Statistik',
              leftIcon: Icons.show_chart_rounded,
              rightLabel: 'Laba Rugi',
              rightIcon: Icons.account_balance_wallet_outlined,
              selectedIndex: _tabIndex,
              onChanged: (i) => setState(() => _tabIndex = i),
            ),
          ),
          Expanded(
            child: _tabIndex == 0
                ? OwnerDashboardScreen(
                    onOpenProfitLoss: () => setState(() => _tabIndex = 1),
                  )
                : const OwnerProfitLossScreen(),
          ),
        ],
      ),
    );
  }
}
