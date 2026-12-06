import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OperationalSessionScreen extends StatefulWidget {
  const OperationalSessionScreen({super.key});

  @override
  State<OperationalSessionScreen> createState() =>
      _OperationalSessionScreenState();
}

class _OperationalSessionScreenState extends State<OperationalSessionScreen> {
  final TextEditingController _openingCtrl =
      TextEditingController(text: '200.000');
  final TextEditingController _closingCtrl = TextEditingController();
  DateTime _selectedSessionDate = DateTime.now();

  @override
  void dispose() {
    _openingCtrl.dispose();
    _closingCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickSessionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedSessionDate,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      helpText: 'Pilih Tanggal Sesi Operasional',
    );
    if (picked != null) {
      setState(() => _selectedSessionDate = picked);
    }
  }

  Future<void> _handleOpenSession(AppProvider provider) async {
    final raw =
        _openingCtrl.text.replaceAll('.', '').replaceAll(',', '').trim();
    final amount = double.tryParse(raw) ?? -1;
    if (amount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan nominal saldo awal tunai yang valid.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final err = await provider.openDailySession(
      amount,
      sessionDate: _selectedSessionDate,
    );
    if (!mounted) return;
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sesi operasional tanggal ${AppFormatters.dateShort(_selectedSessionDate)} berhasil dibuka.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _handleCloseSession(AppProvider provider) async {
    final raw =
        _closingCtrl.text.replaceAll('.', '').replaceAll(',', '').trim();
    final actual = double.tryParse(raw) ?? -1;
    if (actual < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah uang tunai aktual di laci kas.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final err = await provider.closeDailySession(actual);
    if (!mounted) return;
    if (err == null) {
      _closingCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi operasional berhasil ditutup.'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final session = provider.activeSession;
    final isOpen = provider.hasOpenSession;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sesi Operasional Harian')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isOpen ? AppColors.successLight : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      session != null
                          ? AppFormatters.dateFull(session.sessionDate)
                          : AppFormatters.dateFull(_selectedSessionDate),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    StatusPillBadge(
                      text: isOpen ? 'Sesi Aktif' : 'Sesi Ditutup',
                      backgroundColor: isOpen
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.dangerLight,
                      textColor:
                          isOpen ? AppColors.success : AppColors.danger,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isOpen
                      ? 'Toko Sedang Beroperasi'
                      : 'Toko Belum Dibuka / Sudah Tutup',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Setiap sesi mencatat kas awal, transaksi tunai, dan rekonsiliasi tutup kas.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (isOpen && session != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ringkasan Sesi Aktif',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _infoRow('Tanggal Sesi',
                        AppFormatters.dateFull(session.sessionDate)),
                    _infoRow('Dibuka Oleh', session.openedByName),
                    _infoRow('Waktu Buka',
                        '${AppFormatters.timeWib(session.openedAt)} WIB'),
                    _infoRow('Saldo Awal Tunai',
                        AppFormatters.rupiah(session.openingCash)),
                    _infoRow(
                      'Saldo Kas Seharusnya',
                      AppFormatters.rupiah(provider.currentSessionExpectedCash),
                      isBold: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tutup Sesi Operasional',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Hitung total uang tunai fisik di laci kas sebelum menutup sesi.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _closingCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Uang Tunai Aktual di Laci *',
                        prefixText: 'Rp  ',
                        hintText: '250.000',
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                      ),
                      onPressed: provider.isSubmitting
                          ? null
                          : () => _handleCloseSession(provider),
                      icon: const Icon(Icons.lock_outline_rounded),
                      label: const Text('Tutup Sesi Sekarang'),
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            if (session != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Laporan Penutupan Sesi Sebelumnya',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _infoRow('Tanggal Sesi',
                          AppFormatters.dateFull(session.sessionDate)),
                      _infoRow('Saldo Awal Tunai',
                          AppFormatters.rupiah(session.openingCash)),
                      _infoRow('Saldo Kas Seharusnya',
                          AppFormatters.rupiah(session.expectedCash)),
                      _infoRow('Uang Tunai Aktual',
                          AppFormatters.rupiah(session.actualCash ?? 0)),
                      _infoRow(
                        'Selisih Kas',
                        AppFormatters.rupiah(session.cashDifference ?? 0),
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Buka Sesi Operasional Baru',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pilih tanggal kalender dan masukkan modal awal uang tunai di laci kas.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Tanggal Sesi Operasional *',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickSessionDate,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_rounded,
                                color: AppColors.primary, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                AppFormatters.dateFull(_selectedSessionDate),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const Text(
                              'Ubah Tanggal',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _openingCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [ThousandsSeparatorInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Saldo Awal Tunai *',
                        prefixText: 'Rp  ',
                        hintText: '200.000',
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: provider.isSubmitting
                          ? null
                          : () => _handleOpenSession(provider),
                      icon: const Icon(Icons.storefront_rounded),
                      label: const Text('Buka Sesi Operasional'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
