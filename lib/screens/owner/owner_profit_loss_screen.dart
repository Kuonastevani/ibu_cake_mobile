import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../services/export_service.dart';
import '../../widgets/common_cards.dart';
import 'owner_expense_detail_screen.dart';

class OwnerProfitLossScreen extends StatefulWidget {
  const OwnerProfitLossScreen({super.key});

  @override
  State<OwnerProfitLossScreen> createState() => _OwnerProfitLossScreenState();
}

class _OwnerProfitLossScreenState extends State<OwnerProfitLossScreen> {
  String _period = 'Harian';
  DateTime _selectedDate = DateTime.now();
  final List<String> _periods = const [
    'Harian',
    'Mingguan',
    'Bulanan',
    'Tahunan',
    'Tanggal',
  ];
  bool _exporting = false;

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

  String _buildPeriodDetailLabel(DateTime now) {
    switch (_period) {
      case 'Harian':
        return 'Harian (${_formatShortDate(now)})';
      case 'Mingguan':
        final start = now.subtract(const Duration(days: 6));
        return 'Mingguan (${_formatShortDate(start)} - ${_formatShortDate(now)})';
      case 'Bulanan':
        return 'Bulanan (${AppFormatters.monthYear(now)})';
      case 'Tahunan':
        return 'Tahunan (${now.year})';
      default:
        return 'Tanggal (${_formatShortDate(_selectedDate)})';
    }
  }

  Future<void> _pickSpecificDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      helpText: 'Pilih Tanggal Laporan Laba Rugi',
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

    final String badgeLabel =
        _period == 'Tanggal' ? _formatShortDate(_selectedDate) : _period;
    final String detailedPeriodLabel = _buildPeriodDetailLabel(now);

    final txs = provider.allTransactions
        .where((t) => _matchesPeriod(t.createdAt, now))
        .toList();

    final exps = provider.allExpenses
        .where((e) => _matchesPeriod(e.expenseDate, now))
        .toList();

    final totalOmset = txs.fold(0.0, (s, t) => s + t.totalAmount);
    final totalExpense = exps.fold(0.0, (s, e) => s + e.amount);
    final netProfit = totalOmset - totalExpense;

    final tunaiIn = txs
        .where((t) => t.paymentMethod == PaymentMethod.tunai)
        .fold(0.0, (s, t) => s + t.totalAmount);
    final tunaiOut = exps
        .where((e) => e.paymentMethod == PaymentMethod.tunai)
        .fold(0.0, (s, e) => s + e.amount);
    final periodTunaiNet = tunaiIn - tunaiOut;

    final transferIn = txs
        .where((t) => t.paymentMethod == PaymentMethod.qrisTransfer)
        .fold(0.0, (s, t) => s + t.totalAmount);
    final transferOut = exps
        .where((e) => e.paymentMethod == PaymentMethod.qrisTransfer)
        .fold(0.0, (s, e) => s + e.amount);
    final periodTransferNet = transferIn - transferOut;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'IKHTISAR PERFORMA',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    'Laporan Laba Rugi',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              InkWell(
                onTap: _pickSpecificDate,
                borderRadius: BorderRadius.circular(20),
                child: StatusPillBadge(
                  text: badgeLabel,
                  icon: Icons.calendar_today_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Period Pills Identik dengan Statistik Owner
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
                      child: Text(
                        p,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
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

          // Total Omzet Pendapatan Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.trending_up_rounded,
                              color: AppColors.primary, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Total Omzet Pendapatan',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      StatusPillBadge(text: '${txs.length} Transaksi'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppFormatters.rupiah(totalOmset),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'Penjualan Bersih',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Total Beban & Pengeluaran (Selaras dengan Pengeluaran Kasir)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              color: AppColors.danger, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Total Beban & Pengeluaran',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OwnerExpenseDetailScreen(
                              periodLabel: detailedPeriodLabel,
                              filteredExpenses: exps,
                            ),
                          ),
                        ),
                        child: const Text(
                          'Lihat Nota >',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppFormatters.rupiah(totalExpense),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${exps.length} Catatan Pengeluaran Kasir',
                          style: const TextStyle(fontSize: 12),
                        ),
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OwnerExpenseDetailScreen(
                                periodLabel: detailedPeriodLabel,
                                filteredExpenses: exps,
                              ),
                            ),
                          ),
                          child: const Text(
                            'Rincian →',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Highlight Card Laba Bersih Toko
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet_outlined,
                            color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Laba Bersih Toko',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                    StatusPillBadge(
                      text: netProfit >= 0 ? 'Untung' : 'Rugi',
                      backgroundColor: netProfit >= 0
                          ? AppColors.success
                          : AppColors.danger,
                      textColor: Colors.white,
                      icon: Icons.verified_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  AppFormatters.rupiah(netProfit),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Periode: $detailedPeriodLabel',
                  style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tombol Unduh PDF & Unduh Excel sesuai filter tanggal/bulan/tahun
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _exporting
                      ? null
                      : () async {
                          setState(() => _exporting = true);
                          final savedPath = await ExportService.exportPdfReport(
                            periodLabel: detailedPeriodLabel,
                            totalRevenue: totalOmset,
                            totalExpense: totalExpense,
                            tunaiBalance: periodTunaiNet,
                            transferBalance: periodTransferNet,
                            transactions: txs,
                            expenses: exps,
                          );
                          if (!context.mounted) return;
                          setState(() => _exporting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('PDF berhasil diunduh: $savedPath'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Unduh PDF'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceSoft,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  onPressed: _exporting
                      ? null
                      : () async {
                          setState(() => _exporting = true);
                          final savedPath =
                              await ExportService.exportExcelReport(
                            periodLabel: detailedPeriodLabel,
                            totalRevenue: totalOmset,
                            totalExpense: totalExpense,
                            tunaiBalance: periodTunaiNet,
                            transferBalance: periodTransferNet,
                            transactions: txs,
                            expenses: exps,
                            products: provider.products,
                          );
                          if (!context.mounted) return;
                          setState(() => _exporting = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('Excel berhasil diunduh: $savedPath'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                  icon: const Icon(Icons.table_chart_outlined,
                      color: AppColors.primary, size: 18),
                  label: const Text(
                    'Unduh Excel',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
