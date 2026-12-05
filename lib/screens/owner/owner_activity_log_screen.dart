import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerActivityLogScreen extends StatelessWidget {
  const OwnerActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final logs = context.watch<AppProvider>().activityLogs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Log Aktivitas & Audit')),
      body: logs.isEmpty
          ? const EmptyStateView(
              icon: Icons.fact_check_outlined,
              title: 'Belum ada log aktivitas',
              subtitle: 'Perubahan produk, harga, stok, dan sesi tercatat otomatis.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              itemBuilder: (ctx, i) {
                final log = logs[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.surfaceSoft,
                      child: const Icon(Icons.history_edu_rounded,
                          color: AppColors.primary, size: 20),
                    ),
                    title: Text(log.description,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${log.userName} (${log.role.toUpperCase()}) • ${AppFormatters.dateShort(log.createdAt)} ${AppFormatters.timeWib(log.createdAt)}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
