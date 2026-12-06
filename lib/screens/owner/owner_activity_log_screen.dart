import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerActivityLogScreen extends StatefulWidget {
  const OwnerActivityLogScreen({super.key});

  @override
  State<OwnerActivityLogScreen> createState() => _OwnerActivityLogScreenState();
}

class _OwnerActivityLogScreenState extends State<OwnerActivityLogScreen> {
  String _dateFilter = 'Semua';
  DateTime _selectedDate = DateTime.now();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppProvider>().syncAllFromBackend();
      }
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  Future<void> _pickFilterDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
      helpText: 'Filter Log Berdasarkan Tanggal',
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
        _dateFilter = 'Tanggal';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final now = DateTime.now();

    final filteredLogs = provider.activityLogs.where((log) {
      bool matchDate = true;
      if (_dateFilter == 'Hari Ini') {
        matchDate = _isSameDay(log.createdAt, now);
      } else if (_dateFilter == '7 Hari') {
        final todayStart = DateTime(now.year, now.month, now.day);
        final targetStart = DateTime(
            log.createdAt.year, log.createdAt.month, log.createdAt.day);
        final diff = todayStart.difference(targetStart).inDays;
        matchDate = diff >= 0 && diff < 7;
      } else if (_dateFilter == 'Tanggal') {
        matchDate = _isSameDay(log.createdAt, _selectedDate);
      }

      if (!matchDate) return false;
      if (_searchQuery.trim().isEmpty) return true;

      final q = _searchQuery.toLowerCase();
      return log.description.toLowerCase().contains(q) ||
          log.userName.toLowerCase().contains(q) ||
          log.actionType.toLowerCase().contains(q);
    }).toList();

    final filterOptions = [
      'Semua',
      'Hari Ini',
      '7 Hari',
      _dateFilter == 'Tanggal'
          ? AppFormatters.dateShort(_selectedDate)
          : 'Pilih Tanggal',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Log Aktivitas (${filteredLogs.length})'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Log dari Database',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => provider.syncAllFromBackend(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Cari aktivitas, produk, atau nama staf...',
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(filterOptions.length, (index) {
                      final label = filterOptions[index];
                      final isDateTab = index == 3;
                      final active = isDateTab
                          ? _dateFilter == 'Tanggal'
                          : _dateFilter == label;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          avatar: isDateTab
                              ? Icon(
                                  Icons.calendar_month_rounded,
                                  size: 16,
                                  color: active
                                      ? Colors.white
                                      : AppColors.primary,
                                )
                              : null,
                          label: Text(label),
                          selected: active,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          labelStyle: TextStyle(
                            color:
                                active ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          onSelected: (_) {
                            if (isDateTab) {
                              _pickFilterDate();
                            } else {
                              setState(() => _dateFilter = label);
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredLogs.isEmpty
                ? const EmptyStateView(
                    icon: Icons.fact_check_outlined,
                    title: 'Tidak ada log aktivitas',
                    subtitle:
                        'Belum ada riwayat aktivitas yang cocok dengan filter tanggal ini.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filteredLogs.length,
                    itemBuilder: (ctx, i) {
                      final log = filteredLogs[i];
                      final isOwnerLog = log.role.toLowerCase() == 'owner';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 4),
                          leading: CircleAvatar(
                            backgroundColor: isOwnerLog
                                ? AppColors.primaryLight
                                : AppColors.surfaceSoft,
                            child: Icon(
                              isOwnerLog
                                  ? Icons.verified_user_outlined
                                  : Icons.point_of_sale_rounded,
                              color: AppColors.primary,
                              size: 19,
                            ),
                          ),
                          title: Text(
                            log.description,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSoft,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    log.role.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${log.userName} • ${AppFormatters.dateShort(log.createdAt)} ${AppFormatters.timeWib(log.createdAt)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          ),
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
