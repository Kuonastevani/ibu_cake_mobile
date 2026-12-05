import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerDashboardScreen extends StatefulWidget {
  final VoidCallback onOpenProfitLoss;
  const OwnerDashboardScreen({super.key, required this.onOpenProfitLoss});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  String _period = 'Harian';
  final List<String> _periods = const ['Harian', 'Mingguan', 'Bulanan', 'Tahunan'];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final now = DateTime.now();

    final filteredTx = provider.allTransactions.where((t) {
      if (_period == 'Harian') {
        return t.createdAt.year == now.year &&
            t.createdAt.month == now.month &&
            t.createdAt.day == now.day;
      } else if (_period == 'Mingguan') {
        return now.difference(t.createdAt).inDays <= 7;
      } else if (_period == 'Bulanan') {
        return t.createdAt.year == now.year && t.createdAt.month == now.month;
      }
      return t.createdAt.year == now.year;
    }).toList();

    final filteredExp = provider.allExpenses.where((e) {
      if (_period == 'Harian') {
        return e.expenseDate.year == now.year &&
            e.expenseDate.month == now.month &&
            e.expenseDate.day == now.day;
      } else if (_period == 'Mingguan') {
        return now.difference(e.expenseDate).inDays <= 7;
      } else if (_period == 'Bulanan') {
        return e.expenseDate.year == now.year && e.expenseDate.month == now.month;
      }
      return e.expenseDate.year == now.year;
    }).toList();

    final totalOmset = filteredTx.fold(0.0, (s, t) => s + t.totalAmount);
    final totalExpense = filteredExp.fold(0.0, (s, e) => s + e.amount);

    // Hitung Produk Terlaris dari transaksi nyata
    final Map<String, int> qtyMap = {};
    final Map<String, double> revMap = {};
    for (final tx in filteredTx) {
      for (final item in tx.items) {
        qtyMap[item.productName] = (qtyMap[item.productName] ?? 0) + item.quantity;
        revMap[item.productName] = (revMap[item.productName] ?? 0) + item.subtotal;
      }
    }
    final topProducts = revMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Owner Greeting Header sesuai Figma #5
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_rounded,
                    color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${provider.currentUser?.name ?? "Ibu Rina"}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: provider.hasOpenSession
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          provider.hasOpenSession
                              ? 'Sesi Aktif • Outlet Utama'
                              : 'Sesi Tutup • Outlet Utama',
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              StatusPillBadge(
                text: _period,
                icon: Icons.calendar_today_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Period Switcher Pills sesuai Figma #5
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: _periods.map((p) {
                final active = _period == p;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _period = p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        p,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Total Omset Card sesuai Figma #5
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Omset • $_period',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.payments_outlined,
                            color: AppColors.primary, size: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppFormatters.rupiah(totalOmset),
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      StatusPillBadge(
                        text: '${filteredTx.length} Transaksi',
                        backgroundColor: AppColors.successLight,
                        textColor: AppColors.success,
                        icon: Icons.trending_up_rounded,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Keluar: ${AppFormatters.rupiah(totalExpense)}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Ringkasan Saldo Tunai & Transfer Terpisah
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Ringkasan Saldo Kas & Rekening',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                      Icon(Icons.account_balance_wallet_outlined,
                          color: AppColors.primary, size: 18),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Saldo Tunai',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.rupiah(provider.tunaiBalance),
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Saldo Transfer/QRIS',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.rupiah(provider.transferBalance),
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.success),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Tren Pendapatan Card sesuai Figma #5
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Tren Pendapatan',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      StatusPillBadge(text: '• 7 Hari Terakhir'),
                    ],
                  ),
                  const Text('Pergerakan omset harian outlet',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 100,
                    width: double.infinity,
                    child: CustomPaint(painter: _RevenueCurvePainter()),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
                        .map((d) => Text(d,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: d == 'Sab'
                                    ? FontWeight.w800
                                    : FontWeight.w500)))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  SoftHighlightCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: const [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.auto_awesome,
                              size: 14, color: Colors.white),
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pantau pertumbuhan omset dan arus kas harian secara real-time dari setiap sesi kasir.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Produk Terlaris sesuai Figma #5
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Icon(Icons.star_rounded, color: AppColors.primary, size: 20),
                  SizedBox(width: 6),
                  Text('Produk Terlaris',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
              Text('Berdasarkan Omset',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),
          if (topProducts.isEmpty)
            const EmptyStateView(
              icon: Icons.cake_outlined,
              title: 'Belum ada penjualan pada periode ini',
              subtitle: 'Produk terlaris otomatis dihitung setelah kasir mencatat transaksi.',
            )
          else
            ...topProducts.take(3).toList().asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final name = entry.value.key;
              final omset = entry.value.value;
              final qty = qtyMap[name] ?? 0;
              final pct = totalOmset > 0 ? ((omset / totalOmset) * 100).round() : 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Text('$rank',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                  ),
                  title: Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('$qty Terjual • $pct% omset'),
                  trailing: Text(
                    AppFormatters.rupiah(omset),
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 14),
                  ),
                ),
              );
            }),

          const SizedBox(height: 14),
          // Tombol Gelap Laba Rugi sesuai Figma #5
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.textPrimary,
              foregroundColor: Colors.white,
            ),
            onPressed: widget.onOpenProfitLoss,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.account_balance_wallet_outlined, size: 18),
                SizedBox(width: 8),
                Text('Lihat Laporan Laba Rugi Bersih'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.2, size.height * 0.62,
          size.width * 0.35, size.height * 0.65)
      ..quadraticBezierTo(size.width * 0.55, size.height * 0.45,
          size.width * 0.72, size.height * 0.36)
      ..quadraticBezierTo(size.width * 0.85, size.height * 0.12,
          size.width * 0.92, size.height * 0.25)
      ..lineTo(size.width, size.height * 0.42);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
