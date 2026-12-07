import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerDashboardScreen extends StatefulWidget {
  final VoidCallback onOpenProfitLoss;
  const OwnerDashboardScreen({super.key, required this.onOpenProfitLoss});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  String _period = 'Mingguan';
  DateTime _selectedDate = DateTime.now();
  final List<String> _periods = const [
    'Harian',
    'Mingguan',
    'Bulanan',
    'Tahunan',
    'Tanggal',
  ];

  String _shortDayName(int weekday) {
    const names = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  String _shortMonthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return names[(month - 1).clamp(0, 11)];
  }

  String _formatShortDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    return '$day ${_shortMonthName(d.month)} ${d.year}';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  bool _matchesPeriod(DateTime dt, DateTime now) {
    if (_period == 'Harian') {
      return _isSameDay(dt, now);
    } else if (_period == 'Mingguan') {
      final todayStart = DateTime(now.year, now.month, now.day);
      final targetStart = DateTime(dt.year, dt.month, dt.day);
      final diff = todayStart.difference(targetStart).inDays;
      return diff >= 0 && diff < 7;
    } else if (_period == 'Bulanan') {
      return dt.year == now.year && dt.month == now.month;
    } else if (_period == 'Tahunan') {
      return dt.year == now.year;
    } else {
      return _isSameDay(dt, _selectedDate);
    }
  }

  Future<void> _pickSpecificDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _period = 'Tanggal';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final now = DateTime.now();

    final String periodLabel =
        _period == 'Tanggal' ? _formatShortDate(_selectedDate) : _period;

    final filteredTx = provider.allTransactions
        .where((t) => _matchesPeriod(t.createdAt, now))
        .toList();

    final filteredExp = provider.allExpenses
        .where((e) => _matchesPeriod(e.expenseDate, now))
        .toList();

    final totalOmset = filteredTx.fold(0.0, (s, t) => s + t.totalAmount);
    final totalExpense = filteredExp.fold(0.0, (s, e) => s + e.amount);

    // Hitung Saldo Tunai & Transfer/QRIS khusus pada periode yang dipilih
    final tunaiIn = filteredTx
        .where((t) => t.paymentMethod == PaymentMethod.tunai)
        .fold(0.0, (s, t) => s + t.totalAmount);
    final tunaiOut = filteredExp
        .where((e) => e.paymentMethod == PaymentMethod.tunai)
        .fold(0.0, (s, e) => s + e.amount);
    final periodTunaiNet = tunaiIn - tunaiOut;

    final transferIn = filteredTx
        .where((t) => t.paymentMethod == PaymentMethod.qrisTransfer)
        .fold(0.0, (s, t) => s + t.totalAmount);
    final transferOut = filteredExp
        .where((e) => e.paymentMethod == PaymentMethod.qrisTransfer)
        .fold(0.0, (s, e) => s + e.amount);
    final periodTransferNet = transferIn - transferOut;

    // Susun titik grafik Tren Pendapatan sesuai periode aktif
    final List<String> chartLabels = [];
    final List<double> chartValues = [];
    int highlightIdx = 0;
    String chartSubtitle = '';

    if (_period == 'Bulanan') {
      chartSubtitle =
          'Grafik omset per minggu • ${_shortMonthName(now.month)} ${now.year}';
      final ranges = [
        [1, 7],
        [8, 14],
        [15, 21],
        [22, 31],
      ];
      for (int i = 0; i < ranges.length; i++) {
        final startDay = ranges[i][0];
        final endDay = ranges[i][1];
        chartLabels.add('Mgg ${i + 1}');
        final sum = provider.allTransactions
            .where((t) =>
                t.createdAt.year == now.year &&
                t.createdAt.month == now.month &&
                t.createdAt.day >= startDay &&
                t.createdAt.day <= endDay)
            .fold(0.0, (s, t) => s + t.totalAmount);
        chartValues.add(sum);
        if (now.day >= startDay && now.day <= endDay) {
          highlightIdx = i;
        }
      }
    } else if (_period == 'Tahunan') {
      chartSubtitle = 'Grafik omset bulanan • Tahun ${now.year}';
      for (int m = 1; m <= 12; m++) {
        chartLabels.add(_shortMonthName(m));
        final sum = provider.allTransactions
            .where((t) => t.createdAt.year == now.year && t.createdAt.month == m)
            .fold(0.0, (s, t) => s + t.totalAmount);
        chartValues.add(sum);
      }
      highlightIdx = now.month - 1;
    } else if (_period == 'Tanggal') {
      chartSubtitle =
          'Grafik omset sekitar ${_formatShortDate(_selectedDate)} (H-3 s.d. H+3)';
      final base =
          DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
      final days = List.generate(
        7,
        (i) => base.subtract(Duration(days: 3 - i)),
      );
      for (int i = 0; i < days.length; i++) {
        final d = days[i];
        chartLabels.add('${d.day}/${d.month}');
        final sum = provider.allTransactions
            .where((t) => _isSameDay(t.createdAt, d))
            .fold(0.0, (s, t) => s + t.totalAmount);
        chartValues.add(sum);
      }
      highlightIdx = 3;
    } else {
      chartSubtitle = 'Grafik real-time omset 7 hari terakhir';
      final today = DateTime(now.year, now.month, now.day);
      final last7Days = List.generate(
        7,
        (i) => today.subtract(Duration(days: 6 - i)),
      );
      for (int i = 0; i < last7Days.length; i++) {
        final d = last7Days[i];
        chartLabels.add(_shortDayName(d.weekday));
        final sum = provider.allTransactions
            .where((t) => _isSameDay(t.createdAt, d))
            .fold(0.0, (s, t) => s + t.totalAmount);
        chartValues.add(sum);
      }
      highlightIdx = 6;
    }

    final totalChartRevenue = chartValues.fold(0.0, (s, v) => s + v);

    // Hitung Produk Terlaris pada periode terpilih
    final Map<String, int> qtyMap = {};
    final Map<String, double> revMap = {};
    for (final tx in filteredTx) {
      for (final item in tx.items) {
        qtyMap[item.productName] =
            (qtyMap[item.productName] ?? 0) + item.quantity;
        revMap[item.productName] =
            (revMap[item.productName] ?? 0) + item.subtotal;
      }
    }
    final topProducts = revMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
              GestureDetector(
                onTap: _pickSpecificDate,
                child: StatusPillBadge(
                  text: periodLabel,
                  icon: Icons.calendar_today_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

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
                    onTap: () {
                      if (p == 'Tanggal') {
                        _pickSpecificDate();
                      } else {
                        setState(() => _period = p);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (p == 'Tanggal') ...[
                            Icon(
                              Icons.event_rounded,
                              size: 13,
                              color:
                                  active ? Colors.white : AppColors.textPrimary,
                            ),
                            const SizedBox(width: 3),
                          ],
                          Text(
                            p,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color:
                                  active ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          if (_period == 'Tanggal') ...[
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickSpecificDate,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.date_range_rounded,
                            size: 16, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Text(
                          'Menampilkan data: ${_formatShortDate(_selectedDate)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Ganti Tanggal',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Omset • $periodLabel',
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

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Ringkasan Saldo Kas & Rekening • $periodLabel',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ),
                      const Icon(Icons.account_balance_wallet_outlined,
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
                              const Text('Kas Tunai (Periode)',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.rupiah(periodTunaiNet),
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Masuk ${AppFormatters.rupiahCompact(tunaiIn)} • Keluar ${AppFormatters.rupiahCompact(tunaiOut)}',
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary),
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
                              const Text('Transfer/QRIS (Periode)',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.rupiah(periodTransferNet),
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.success),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Masuk ${AppFormatters.rupiahCompact(transferIn)} • Keluar ${AppFormatters.rupiahCompact(transferOut)}',
                                style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total Saldo Aktif Toko: Tunai ${AppFormatters.rupiah(provider.tunaiBalance)} • Rekening ${AppFormatters.rupiah(provider.transferBalance)}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tren Pendapatan',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      StatusPillBadge(
                        text: AppFormatters.rupiahCompact(totalChartRevenue),
                      ),
                    ],
                  ),
                  Text(chartSubtitle,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 125,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _RevenueCurvePainter(
                        values: chartValues,
                        highlightIndex: highlightIdx,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(chartLabels.length, (idx) {
                      final isFocus = idx == highlightIdx;
                      return Expanded(
                        child: Column(
                          children: [
                            Text(
                              chartLabels[idx],
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: chartLabels.length > 7 ? 9.5 : 11,
                                fontWeight:
                                    isFocus ? FontWeight.w800 : FontWeight.w500,
                                color: isFocus
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              chartValues[idx] > 0
                                  ? AppFormatters.rupiahCompact(
                                      chartValues[idx])
                                  : '0',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: chartLabels.length > 7 ? 8 : 9,
                                fontWeight: FontWeight.w700,
                                color: chartValues[idx] > 0
                                    ? AppColors.textPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  SoftHighlightCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 14,
                          backgroundColor: AppColors.primary,
                          child: Icon(Icons.auto_awesome,
                              size: 14, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Omset $periodLabel: ${AppFormatters.rupiah(totalOmset)} • Total grafik rentang ini: ${AppFormatters.rupiah(totalChartRevenue)}.',
                            style: const TextStyle(fontSize: 12),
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
              subtitle:
                  'Produk terlaris otomatis dihitung setelah kasir mencatat transaksi.',
            )
          else
            ...topProducts.take(3).toList().asMap().entries.map((entry) {
              final rank = entry.key + 1;
              final name = entry.value.key;
              final omset = entry.value.value;
              final qty = qtyMap[name] ?? 0;
              final pct =
                  totalOmset > 0 ? ((omset / totalOmset) * 100).round() : 0;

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
  final List<double> values;
  final int highlightIndex;
  _RevenueCurvePainter({
    required this.values,
    required this.highlightIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;
    for (int g = 1; g <= 3; g++) {
      final gy = size.height * (g / 4);
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
    }

    final maxVal = values.reduce(math.max);
    final topPad = 14.0;
    final bottomPad = 14.0;
    final usableHeight = size.height - topPad - bottomPad;
    final stepX =
        values.length > 1 ? size.width / (values.length - 1) : size.width;

    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final ratio = maxVal > 0 ? (values[i] / maxVal) : 0.0;
      final x = i * stepX;
      final y = (size.height - bottomPad) - (ratio * usableHeight);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height - bottomPad)
      ..lineTo(points.first.dx, size.height - bottomPad)
      ..close();

    final fillPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(linePath, strokePaint);

    final dotFill = Paint()..color = AppColors.primary;
    final dotRing = Paint()..color = Colors.white;
    for (int i = 0; i < points.length; i++) {
      final isFocus = i == highlightIndex;
      canvas.drawCircle(points[i], isFocus ? 5.5 : 4, dotRing);
      canvas.drawCircle(points[i], isFocus ? 4 : 2.8, dotFill);
    }
  }

  @override
  bool shouldRepaint(covariant _RevenueCurvePainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.highlightIndex != highlightIndex;
}

