import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/finance_and_log_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerExpenseDetailScreen extends StatefulWidget {
  const OwnerExpenseDetailScreen({super.key});

  @override
  State<OwnerExpenseDetailScreen> createState() =>
      _OwnerExpenseDetailScreenState();
}

class _OwnerExpenseDetailScreenState extends State<OwnerExpenseDetailScreen> {
  String _selectedFilter = 'Semua';
  final List<String> _filters = const [
    'Semua',
    'Bahan Baku',
    'Kemasan',
    'Operasional',
    'Lainnya',
  ];

  void _showReceiptDialog(ExpenseModel e) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(e.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${e.category}'),
            Text('Nominal: ${AppFormatters.rupiah(e.amount)}'),
            Text('Dicatat oleh: ${e.userName}'),
            const SizedBox(height: 12),
            if (e.receiptImageUrl != null &&
                File(e.receiptImageUrl!).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(e.receiptImageUrl!),
                    height: 240, width: double.infinity, fit: BoxFit.cover),
              )
            else
              Container(
                height: 120,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text('Foto nota fisik tidak dilampirkan',
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<AppProvider>().allExpenses;
    final filtered = _selectedFilter == 'Semua'
        ? expenses
        : expenses.where((e) => e.category == _selectedFilter).toList();
    final total = filtered.fold(0.0, (s, e) => s + e.amount);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Owner Rincian Pengeluaran')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SoftHighlightCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PERIODE BERJALAN • ${AppFormatters.monthYear(DateTime.now()).toUpperCase()}',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Daftar nota pembelanjaan toko Rumah Ibu Cake',
                    style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Akumulasi Beban',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.rupiah(total),
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((f) {
                  final active = _selectedFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: active,
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.surface,
                      labelStyle: TextStyle(
                        color: active ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setState(() => _selectedFilter = f),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              const EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: 'Belum ada rincian pengeluaran',
                subtitle: 'Catatan pengeluaran kasir maupun owner akan tampil di sini.',
              )
            else
              ...filtered.map((e) => Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.category} • ${AppFormatters.timeWib(e.expenseDate)}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            e.title,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Dicatat oleh ${e.userName}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppFormatters.rupiah(e.amount),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: const [
                              Icon(Icons.check_rounded,
                                  size: 15, color: AppColors.success),
                              SizedBox(width: 4),
                              Text(
                                'Nota Terverifikasi',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.success),
                              ),
                            ],
                          ),
                          if (e.receiptImageUrl != null &&
                              File(e.receiptImageUrl!).existsSync()) ...[
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.file(
                                File(e.receiptImageUrl!),
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () => _showReceiptDialog(e),
                            child: const Text('Lihat Nota'),
                          ),
                        ],
                      ),
                    ),
                  )),
          ],
        ),
      ),
    );
  }
}
