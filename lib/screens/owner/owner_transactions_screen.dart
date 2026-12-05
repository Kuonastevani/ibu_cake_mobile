import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerTransactionsScreen extends StatefulWidget {
  const OwnerTransactionsScreen({super.key});

  @override
  State<OwnerTransactionsScreen> createState() =>
      _OwnerTransactionsScreenState();
}

class _OwnerTransactionsScreenState extends State<OwnerTransactionsScreen> {
  String _methodFilter = 'Semua';
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<AppProvider>().allTransactions;
    final filtered = all.where((t) {
      final matchMethod = _methodFilter == 'Semua' ||
          (_methodFilter == 'Tunai' && t.paymentMethod == PaymentMethod.tunai) ||
          (_methodFilter == 'QRIS / Transfer' &&
              t.paymentMethod == PaymentMethod.qrisTransfer);
      final matchDate = _selectedDate == null ||
          (t.createdAt.year == _selectedDate!.year &&
              t.createdAt.month == _selectedDate!.month &&
              t.createdAt.day == _selectedDate!.day);
      return matchMethod && matchDate;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Seluruh Transaksi Toko'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate ?? DateTime.now(),
                firstDate: DateTime(2025),
                lastDate: DateTime(2030),
              );
              setState(() => _selectedDate = picked);
            },
          ),
          if (_selectedDate != null)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              onPressed: () => setState(() => _selectedDate = null),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: ['Semua', 'Tunai', 'QRIS / Transfer']
                  .map((m) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(m),
                          selected: _methodFilter == m,
                          onSelected: (_) => setState(() => _methodFilter = m),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const EmptyStateView(
                    icon: Icons.receipt_long_outlined,
                    title: 'Tidak ada transaksi ditemukan',
                    subtitle: 'Sesuaikan filter tanggal atau metode pembayaran.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final tx = filtered[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ExpansionTile(
                          title: Text(
                            '${tx.invoiceNumber} • ${AppFormatters.rupiah(tx.totalAmount)}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${AppFormatters.dateShort(tx.createdAt)} ${AppFormatters.timeWib(tx.createdAt)} • ${tx.paymentMethod.label} • Kasir: ${tx.cashierName}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: Column(
                                children: tx.items
                                    .map((it) => Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                                '${it.quantity}x ${it.productName}'),
                                            Text(AppFormatters.rupiah(
                                                it.subtotal)),
                                          ],
                                        ))
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
