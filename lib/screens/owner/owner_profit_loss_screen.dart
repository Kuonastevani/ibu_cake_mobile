import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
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
  String _period = 'Bulanan';
  final List<String> _periods = const ['Harian', 'Mingguan', 'Bulanan', 'Tahunan'];
  bool _exporting = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final now = DateTime.now();

    final txs = provider.allTransactions.where((t) {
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

    final exps = provider.allExpenses.where((e) {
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

    final totalOmset = txs.fold(0.0, (s, t) => s + t.totalAmount);
    final totalExpense = exps.fold(0.0, (s, e) => s + e.amount);
    final netProfit = totalOmset - totalExpense;

    final bahanBaku = exps
        .where((e) => e.category == 'Bahan Baku')
        .fold(0.0, (s, e) => s + e.amount);
    final operasional = exps
        .where((e) => e.category == 'Operasional')
        .fold(0.0, (s, e) => s + e.amount);
    final kemasan = exps
        .where((e) => e.category == 'Kemasan' || e.category == 'Lainnya')
        .fold(0.0, (s, e) => s + e.amount);

    int pct(double part) =>
        totalExpense > 0 ? ((part / totalExpense) * 100).round() : 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('IKHTISAR PERFORMA',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary)),
                  Text('Laporan Laba Rugi',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                ],
              ),
              StatusPillBadge(
                text: AppFormatters.monthYear(now),
                icon: Icons.calendar_today_outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Period Pills sesuai Figma #6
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
                      Row(
                        children: const [
                          Icon(Icons.trending_up_rounded,
                              color: AppColors.primary, size: 18),
                          SizedBox(width: 8),
                          Text('Total Omzet Pendapatan',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary)),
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
                            fontSize: 24, fontWeight: FontWeight.w800),
                      ),
                      const Text('Penjualan Bersih',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Total Beban & Pengeluaran Card sesuai Figma #6
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.receipt_long_outlined,
                              color: AppColors.danger, size: 18),
                          SizedBox(width: 8),
                          Text('Total Beban & Pengeluaran',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const OwnerExpenseDetailScreen()),
                        ),
                        child: const Text(
                          'Lihat Nota >',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    AppFormatters.rupiah(totalExpense),
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${exps.length} Bukti Pengeluaran Tercatat',
                            style: const TextStyle(fontSize: 12)),
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const OwnerExpenseDetailScreen()),
                          ),
                          child: const Text(
                            'Rincian →',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                decoration: TextDecoration.underline),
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

          // Highlight Card Laba Bersih Toko sesuai Figma #6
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
                    Row(
                      children: const [
                        Icon(Icons.account_balance_wallet_outlined,
                            color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('Laba Bersih Toko',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13)),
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
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Komposisi Biaya Toko sesuai Figma #6
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Komposisi Biaya Toko',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const Text('Alokasi pengeluaran operasional',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _costBox('Bahan Baku', '${pct(bahanBaku)}%',
                          AppFormatters.rupiahCompact(bahanBaku)),
                      const SizedBox(width: 8),
                      _costBox('Operasional', '${pct(operasional)}%',
                          AppFormatters.rupiahCompact(operasional)),
                      const SizedBox(width: 8),
                      _costBox('Kemasan/Lain', '${pct(kemasan)}%',
                          AppFormatters.rupiahCompact(kemasan)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Tombol Unduh PDF & Unduh Excel sesuai Figma #6
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _exporting
                      ? null
                      : () async {
                          setState(() => _exporting = true);
                          await ExportService.exportPdfReport(
                            periodLabel: _period,
                            totalRevenue: totalOmset,
                            totalExpense: totalExpense,
                            tunaiBalance: provider.tunaiBalance,
                            transferBalance: provider.transferBalance,
                            transactions: txs,
                            expenses: exps,
                          );
                          if (mounted) setState(() => _exporting = false);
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
                        borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: _exporting
                      ? null
                      : () async {
                          setState(() => _exporting = true);
                          await ExportService.exportExcelReport(
                            periodLabel: _period,
                            totalRevenue: totalOmset,
                            totalExpense: totalExpense,
                            tunaiBalance: provider.tunaiBalance,
                            transferBalance: provider.transferBalance,
                            transactions: txs,
                            expenses: exps,
                            products: provider.products,
                          );
                          if (mounted) setState(() => _exporting = false);
                        },
                  icon: const Icon(Icons.table_chart_outlined,
                      color: AppColors.primary, size: 18),
                  label: const Text(
                    'Unduh Excel',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _costBox(String label, String percent, String amountText) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(percent,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text(amountText,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

