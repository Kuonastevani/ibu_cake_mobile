import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class OwnerFinanceScreen extends StatefulWidget {
  const OwnerFinanceScreen({super.key});

  @override
  State<OwnerFinanceScreen> createState() => _OwnerFinanceScreenState();
}

class _OwnerFinanceScreenState extends State<OwnerFinanceScreen> {
  Future<void> _showManualEntryDialog({required bool isIncome}) async {
    String account = 'tunai';
    bool isInitial = false;
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: Text(isIncome
              ? 'Catat Uang Masuk / Saldo Awal'
              : 'Catat Uang Keluar'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Akun Tunai'),
                      selected: account == 'tunai',
                      onSelected: (_) => setDlg(() => account = 'tunai'),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Rekening / Transfer'),
                      selected: account == 'transfer',
                      onSelected: (_) => setDlg(() => account = 'transfer'),
                    ),
                  ],
                ),
                if (isIncome)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isInitial,
                    title: const Text('Tandai sebagai Saldo Awal',
                        style: TextStyle(fontSize: 13)),
                    onChanged: (v) => setDlg(() => isInitial = v ?? false),
                  ),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Nominal *', prefixText: 'Rp '),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Keterangan *'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 42)),
              onPressed: () {
                final val = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (val <= 0 || descCtrl.text.trim().isEmpty) return;
                context.read<AppProvider>().recordManualFinance(
                      accountType: account,
                      isIncome: isIncome,
                      amount: val,
                      description: descCtrl.text,
                      isInitialBalance: isInitial,
                    );
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showTransferDialog() async {
    bool tunaiToTransfer = true;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Perpindahan Saldo Internal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Perpindahan dana antar akun bukan pemasukan atau pengeluaran.',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 10),
              ChoiceChip(
                label: const Text('Tunai → Rekening Bank'),
                selected: tunaiToTransfer,
                onSelected: (_) => setDlg(() => tunaiToTransfer = true),
              ),
              const SizedBox(height: 6),
              ChoiceChip(
                label: const Text('Rekening Bank → Tunai'),
                selected: !tunaiToTransfer,
                onSelected: (_) => setDlg(() => tunaiToTransfer = false),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: 'Nominal *', prefixText: 'Rp '),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                    labelText: 'Catatan (mis. Setor tunai BRI)'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(110, 42)),
              onPressed: () {
                final val = double.tryParse(amountCtrl.text.trim()) ?? 0;
                final err = context.read<AppProvider>().transferBetweenAccounts(
                      tunaiToTransfer: tunaiToTransfer,
                      amount: val,
                      note: noteCtrl.text,
                    );
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                Navigator.pop(ctx);
              },
              child: const Text('Pindahkan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Keuangan & Saldo Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SoftHighlightCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SALDO TUNAI',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.rupiah(provider.tunaiBalance),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SALDO REKENING',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success)),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.rupiah(provider.transferBalance),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showManualEntryDialog(isIncome: true),
                    icon: const Icon(Icons.add_circle_outline, size: 18),
                    label: const Text('Uang Masuk',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger),
                    onPressed: () => _showManualEntryDialog(isIncome: false),
                    icon: const Icon(Icons.remove_circle_outline, size: 18),
                    label: const Text('Uang Keluar',
                        style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
              ),
              onPressed: _showTransferDialog,
              icon: const Icon(Icons.swap_horiz_rounded),
              label: const Text('Perpindahan Saldo (Tunai ↔ Rekening)'),
            ),
            const SizedBox(height: 20),
            const Text('Riwayat Keuangan & Mutasi',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            if (provider.financialMovements.isEmpty)
              const EmptyStateView(
                icon: Icons.account_balance_outlined,
                title: 'Belum ada riwayat mutasi keuangan',
                subtitle: 'Setiap penjualan, pengeluaran, dan transfer dana tercatat di sini.',
              )
            else
              ...provider.financialMovements.map((m) {
                final isTransfer = m.sourceType == 'internal_transfer';
                final isIn = m.movementType == 'in';
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isTransfer
                          ? AppColors.warningLight
                          : isIn
                              ? AppColors.successLight
                              : AppColors.dangerLight,
                      child: Icon(
                        isTransfer
                            ? Icons.swap_horiz_rounded
                            : isIn
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                        color: isTransfer
                            ? AppColors.warning
                            : isIn
                                ? AppColors.success
                                : AppColors.danger,
                      ),
                    ),
                    title: Text(m.description,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text(
                        '${m.accountType.toUpperCase()} • ${AppFormatters.dateShort(m.createdAt)} ${AppFormatters.timeWib(m.createdAt)}'),
                    trailing: Text(
                      '${isTransfer ? "" : (isIn ? "+" : "-")}${AppFormatters.rupiah(m.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isTransfer
                            ? AppColors.warning
                            : isIn
                                ? AppColors.success
                                : AppColors.danger,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
