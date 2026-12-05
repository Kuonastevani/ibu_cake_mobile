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
  final TextEditingController _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleOpenSession() async {
    final cash =
        double.tryParse(_amountCtrl.text.replaceAll('.', '').trim()) ?? -1;
    if (cash < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Masukkan saldo awal tunai yang valid (minimal Rp 0).')),
      );
      return;
    }
    final err = await context.read<AppProvider>().openDailySession(cash);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.danger),
      );
    } else {
      _amountCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi operasional harian berhasil dibuka!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _handleCloseSession() async {
    final actual =
        double.tryParse(_amountCtrl.text.replaceAll('.', '').trim()) ?? -1;
    if (actual < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Masukkan jumlah uang tunai fisik aktual di laci kasir.')),
      );
      return;
    }
    final confirm = await showConfirmDeleteDialog(
      context,
      title: 'Tutup Sesi Operasional?',
      message:
          'Setelah sesi ditutup, kasir tidak dapat mencatat transaksi baru untuk hari ini.',
      confirmText: 'Tutup Sesi',
    );
    if (!confirm || !mounted) return;

    final err = await context.read<AppProvider>().closeDailySession(actual);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.danger),
      );
    } else {
      _amountCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final session = provider.activeSession;
    final isOpen = provider.hasOpenSession;
    final expectedCash = provider.currentSessionExpectedCash;
    final typedActual =
        double.tryParse(_amountCtrl.text.replaceAll('.', '').trim()) ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sesi Operasional Harian')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SoftHighlightCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppFormatters.dateFull(DateTime.now()),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      StatusPillBadge(
                        text: isOpen ? 'Sesi Aktif' : 'Sesi Ditutup',
                        backgroundColor: isOpen
                            ? AppColors.successLight
                            : AppColors.dangerLight,
                        textColor:
                            isOpen ? AppColors.success : AppColors.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isOpen
                        ? 'Kasir Siap Melayani Transaksi'
                        : 'Toko Belum Dibuka / Sudah Tutup',
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Aturan toko: 1 sesi operasional per hari (buka pagi hingga tutup sore).',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (!isOpen && session == null) ...[
              // Form Buka Sesi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Buka Sesi Operasional Baru',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text(
                        'Masukkan modal uang tunai awal di laci kasir.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Saldo Awal Uang Tunai',
                          prefixText: 'Rp ',
                          hintText: 'Contoh: 300000',
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _handleOpenSession,
                        icon: const Icon(Icons.lock_open_rounded),
                        label: const Text('Buka Sesi Sekarang'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (isOpen && session != null) ...[
              // Ringkasan Sesi Aktif & Form Tutup Sesi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Ringkasan Kas Fisik Berjalan',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      _row('Waktu Buka',
                          AppFormatters.timeWib(session.openedAt)),
                      _row('Saldo Awal Tunai',
                          AppFormatters.rupiah(session.openingCash)),
                      _row('Saldo Kas Seharusnya (Tunai)',
                          AppFormatters.rupiah(expectedCash),
                          bold: true),
                      const SizedBox(height: 6),
                      const Text(
                        '* Pembayaran QRIS/Transfer tidak dihitung sebagai uang fisik laci.',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const Divider(height: 24),
                      const Text('Penutupan Sesi (Akhir Hari)',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _amountCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Jumlah Uang Tunai Aktual di Laci',
                          prefixText: 'Rp ',
                        ),
                      ),
                      if (_amountCtrl.text.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (typedActual - expectedCash) == 0
                                ? AppColors.successLight
                                : AppColors.warningLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Estimasi Selisih Kas:',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                              Text(
                                AppFormatters.rupiah(
                                    typedActual - expectedCash),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.danger),
                        onPressed: _handleCloseSession,
                        icon: const Icon(Icons.lock_outline_rounded),
                        label: const Text('Tutup Sesi Operasional'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (session != null) ...[
              // Sesi Sudah Ditutup
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Laporan Penutupan Sesi Hari Ini',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      _row('Saldo Awal Tunai',
                          AppFormatters.rupiah(session.openingCash)),
                      _row('Saldo Kas Seharusnya',
                          AppFormatters.rupiah(session.expectedCash)),
                      _row('Uang Tunai Aktual',
                          AppFormatters.rupiah(session.actualCash ?? 0)),
                      _row('Selisih Kas',
                          AppFormatters.rupiah(session.cashDifference ?? 0),
                          bold: true),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String k, String v, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
          Text(v,
              style: TextStyle(
                  fontSize: bold ? 15 : 13,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                  color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}
