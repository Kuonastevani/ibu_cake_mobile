import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class KasirTransactionHistoryScreen extends StatelessWidget {
  const KasirTransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final txs = context.watch<AppProvider>().visibleTransactions;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Riwayat Transaksi Kasir')),
      body: txs.isEmpty
          ? const EmptyStateView(
              icon: Icons.history_rounded,
              title: 'Belum Ada Transaksi',
              subtitle: 'Seluruh transaksi yang kamu proses akan tampil di sini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: txs.length,
              itemBuilder: (ctx, i) {
                final tx = txs[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    title: Text(
                      '${tx.invoiceNumber} • ${AppFormatters.rupiah(tx.totalAmount)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 14),
                    ),
                    subtitle: Text(
                      '${AppFormatters.dateShort(tx.createdAt)} ${AppFormatters.timeWib(tx.createdAt)} • ${tx.paymentMethod.label}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(),
                            ...tx.items.map((item) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 3),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                          '${item.quantity}x ${item.productName}'),
                                      Text(AppFormatters.rupiah(item.subtotal)),
                                    ],
                                  ),
                                )),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Kembalian',
                                    style: TextStyle(
                                        color: AppColors.textSecondary)),
                                Text(
                                  AppFormatters.rupiah(tx.changeAmount),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.success),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
