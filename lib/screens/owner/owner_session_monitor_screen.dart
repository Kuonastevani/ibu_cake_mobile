import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerSessionMonitorScreen extends StatelessWidget {
  const OwnerSessionMonitorScreen({super.key});

  Future<void> _reopenDialog(BuildContext context, int sessionId) async {
    final reasonCtrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buka Kembali Sesi Operasional'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Alasan Pembukaan Kembali *',
            hintText: 'Contoh: Koreksi transaksi kasir sore',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 42)),
            onPressed: () async {
              final err = await context
                  .read<AppProvider>()
                  .reopenSessionByOwner(sessionId, reasonCtrl.text);
              if (!ctx.mounted) return;
              if (err != null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(err)));
                return;
              }
              Navigator.pop(ctx);
            },
            child: const Text('Buka Kembali'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<AppProvider>().sessionHistory;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Monitoring Sesi Operasional'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data Sesi',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => context.read<AppProvider>().syncAllFromBackend(),
          ),
        ],
      ),
      body: sessions.isEmpty
          ? const EmptyStateView(
              icon: Icons.lock_clock_outlined,
              title: 'Belum ada riwayat sesi',
              subtitle: 'Sesi operasional harian yang dibuka kasir akan tampil di sini.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sessions.length,
              itemBuilder: (ctx, i) {
                final s = sessions[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppFormatters.dateFull(s.sessionDate),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            StatusPillBadge(
                              text: s.isOpen ? 'AKTIF' : 'DITUTUP',
                              backgroundColor: s.isOpen
                                  ? AppColors.successLight
                                  : AppColors.dangerLight,
                              textColor: s.isOpen
                                  ? AppColors.success
                                  : AppColors.danger,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Dibuka oleh: ${s.openedByName} (${AppFormatters.timeWib(s.openedAt)})'),
                        if (s.closedAt != null)
                          Text('Ditutup: ${AppFormatters.timeWib(s.closedAt!)}'),
                        const Divider(height: 18),
                        Text('Saldo Awal Tunai: ${AppFormatters.rupiah(s.openingCash)}'),
                        Text('Kas Seharusnya: ${AppFormatters.rupiah(s.expectedCash)}'),
                        if (s.actualCash != null)
                          Text('Kas Aktual: ${AppFormatters.rupiah(s.actualCash!)}'),
                        if (s.cashDifference != null)
                          Text(
                            'Selisih Kas: ${AppFormatters.rupiah(s.cashDifference!)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: s.cashDifference == 0
                                  ? AppColors.success
                                  : AppColors.danger,
                            ),
                          ),
                        if (s.reopenReason != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Catatan Reopen: ${s.reopenReason}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.warning),
                            ),
                          ),
                        if (!s.isOpen) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _reopenDialog(context, s.id),
                            icon: const Icon(Icons.lock_open_rounded, size: 18),
                            label: const Text('Buka Kembali Sesi'),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

