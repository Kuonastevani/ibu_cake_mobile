import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/finance_and_log_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';
import '../../widgets/local_image_view.dart';

class OwnerExpenseDetailScreen extends StatefulWidget {
  final String? periodLabel;
  final List<ExpenseModel>? filteredExpenses;

  const OwnerExpenseDetailScreen({
    super.key,
    this.periodLabel,
    this.filteredExpenses,
  });

  @override
  State<OwnerExpenseDetailScreen> createState() =>
      _OwnerExpenseDetailScreenState();
}

class _OwnerExpenseDetailScreenState extends State<OwnerExpenseDetailScreen> {
  String _searchQuery = '';

  void _showReceiptDialog(ExpenseModel e) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(e.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tanggal: ${AppFormatters.dateFull(e.expenseDate)} • ${AppFormatters.timeWib(e.expenseDate)} WIB',
            ),
            const SizedBox(height: 4),
            Text('Nominal: ${AppFormatters.rupiah(e.amount)}'),
            Text('Metode: ${e.paymentMethod.label}'),
            Text('Dicatat oleh: ${e.userName}'),
            const SizedBox(height: 12),
            if (e.receiptImageUrl != null && e.receiptImageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LocalImageView(
                  path: e.receiptImageUrl!,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                height: 110,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Foto nota fisik tidak dilampirkan',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final providerExpenses = context.watch<AppProvider>().allExpenses;
    final baseList = widget.filteredExpenses ?? providerExpenses;
    final filtered = _searchQuery.trim().isEmpty
        ? baseList
        : baseList
            .where((e) =>
                e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                e.userName.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    final total = filtered.fold(0.0, (s, e) => s + e.amount);
    final headerPeriod = widget.periodLabel ?? 'Semua Periode';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rincian Pengeluaran Toko')),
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
                    'PERIODE • ${headerPeriod.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Selaras dengan catatan pengeluaran kasir (${filtered.length} transaksi keluar)',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Total Beban & Pengeluaran',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.rupiah(total),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Cari nama pengeluaran atau kasir...',
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              const EmptyStateView(
                icon: Icons.receipt_long_outlined,
                title: 'Belum ada rincian pengeluaran',
                subtitle:
                    'Catatan pengeluaran yang diinput kasir pada periode ini akan tampil di sini.',
              )
            else
              ...filtered.map(
                (e) => Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${AppFormatters.dateShort(e.expenseDate)} • ${AppFormatters.timeWib(e.expenseDate)} WIB',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            StatusPillBadge(
                              text: e.paymentMethod.label,
                              backgroundColor: AppColors.surfaceSoft,
                              textColor: AppColors.textPrimary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          e.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Dicatat oleh ${e.userName}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppFormatters.rupiah(e.amount),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              (e.receiptImageUrl != null &&
                                      e.receiptImageUrl!.isNotEmpty)
                                  ? Icons.check_circle_rounded
                                  : Icons.receipt_outlined,
                              size: 15,
                              color: (e.receiptImageUrl != null &&
                                      e.receiptImageUrl!.isNotEmpty)
                                  ? AppColors.success
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              (e.receiptImageUrl != null &&
                                      e.receiptImageUrl!.isNotEmpty)
                                  ? 'Bukti Nota Terlampir'
                                  : 'Catatan Pengeluaran Kasir',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: (e.receiptImageUrl != null &&
                                        e.receiptImageUrl!.isNotEmpty)
                                    ? AppColors.success
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (e.receiptImageUrl != null &&
                            e.receiptImageUrl!.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: LocalImageView(
                              path: e.receiptImageUrl!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _showReceiptDialog(e),
                          icon: const Icon(Icons.visibility_outlined, size: 18),
                          label: const Text('Lihat Detail & Nota'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

