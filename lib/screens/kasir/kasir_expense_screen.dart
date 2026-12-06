import '../../core/services/cloudinary_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/finance_and_log_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';
import '../../widgets/local_image_view.dart';

class KasirExpenseScreen extends StatefulWidget {
  const KasirExpenseScreen({super.key});

  @override
  State<KasirExpenseScreen> createState() => _KasirExpenseScreenState();
}

class _KasirExpenseScreenState extends State<KasirExpenseScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  String? _receiptPath;
  ExpenseModel? _editingExpense;

  Future<void> _pickReceiptImage() async {
    final picked = await ImagePicker().pickImage(
                        source: ImageSource.gallery,
                        maxWidth: 800,
                        imageQuality: 80,
                      );
                      if (picked != null) {
                        try {
                          final bytes = await picked.readAsBytes();
                          final secureUrl = await CloudinaryService.uploadImage(
                            bytes: bytes,
                            filename: picked.name,
                            folder: 'ibu_cake/receipts',
                          );
                          if (!mounted) return;
                          setState(() => _receiptPath = secureUrl);
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Gagal mengunggah foto nota: ')),
                          );
                        }
                      }
  }

  Future<void> _saveExpense() async {
    final title = _titleCtrl.text.trim();
    final amount =
        double.tryParse(_amountCtrl.text.replaceAll('.', '').trim()) ?? 0;

    if (title.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nama barang dan nominal pengeluaran yang valid.'),
        ),
      );
      return;
    }

    final provider = context.read<AppProvider>();
    if (_editingExpense != null) {
      await provider.updateExpense(
        id: _editingExpense!.id,
        title: title,
        category: 'Operasional',
        amount: amount,
        paymentMethod: PaymentMethod.tunai,
        receiptImageUrl: _receiptPath,
      );
      setState(() => _editingExpense = null);
    } else {
      final err = await provider.addExpense(
        title: title,
        category: 'Operasional',
        amount: amount,
        paymentMethod: PaymentMethod.tunai,
        receiptImageUrl: _receiptPath,
      );
      if (!mounted) return;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: AppColors.danger),
        );
        return;
      }
    }

    _titleCtrl.clear();
    _amountCtrl.clear();
    setState(() => _receiptPath = null);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pengeluaran mendadak berhasil dicatat.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _startEdit(ExpenseModel e) {
    setState(() {
      _editingExpense = e;
      _titleCtrl.text = e.title;
      _amountCtrl.text = ThousandsSeparatorInputFormatter.formatDigits(e.amount.toStringAsFixed(0));
      _receiptPath = e.receiptImageUrl;
    });
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final todayExpenses = provider.todayExpenses;
    final totalOut = todayExpenses.fold(0.0, (s, e) => s + e.amount);

    return SingleChildScrollView(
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
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 15, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Hari Ini, ${AppFormatters.dateFull(DateTime.now())}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    StatusPillBadge(
                        text: '${todayExpenses.length} Pengeluaran'),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'TOTAL KAS KELUAR (TUNAI)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormatters.rupiah(totalOut),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.danger,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: const [
                    Icon(Icons.circle, size: 8, color: AppColors.danger),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Otomatis memotong kas laci tunai sesi berjalan',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _editingExpense != null
                            ? 'Edit Pengeluaran'
                            : 'Catat Pengeluaran Mendadak',
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      if (_editingExpense != null)
                        TextButton(
                          onPressed: () {
                            _titleCtrl.clear();
                            _amountCtrl.clear();
                            setState(() {
                              _editingExpense = null;
                              _receiptPath = null;
                            });
                          },
                          child: const Text('Batal Edit'),
                        ),
                    ],
                  ),
                  const Text(
                    'Isi nama barang, nominal kas keluar, dan foto nota pembelian.',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  const Text('Nama Barang / Keperluan *',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      fillColor: AppColors.surfaceSoft,
                      hintText: 'Contoh: Plastik Kemasan / Gas LPG',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Nominal Pengeluaran *',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                    decoration: const InputDecoration(
                      fillColor: AppColors.surfaceSoft,
                      prefixText: 'Rp  ',
                      hintText: '25000',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Foto Nota / Struk Pembelian',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: _pickReceiptImage,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _receiptPath != null
                                ? 'Foto nota terlampir'
                                : 'Belum ada foto nota (opsional)',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: const [
                              Icon(Icons.camera_alt_outlined,
                                  size: 16, color: AppColors.primary),
                              SizedBox(width: 6),
                              Text(
                                'Pilih / Ambil Foto Nota',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: AppColors.textPrimary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _saveExpense,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(_editingExpense != null
                        ? 'Perbarui Pengeluaran'
                        : 'Simpan Pengeluaran'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('Pengeluaran Hari Ini',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  StatusPillBadge(text: '${todayExpenses.length} Item'),
                ],
              ),
              const Text('Terbaru di atas',
                  style:
                      TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),
          if (todayExpenses.isEmpty)
            const EmptyStateView(
              icon: Icons.receipt_outlined,
              title: 'Belum ada pengeluaran hari ini',
              subtitle: 'Catat pengeluaran mendadak kasir lewat form di atas.',
            )
          else
            ...todayExpenses.map((e) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 52,
                          height: 52,
                          color: AppColors.surfaceSoft,
                          child: (e.receiptImageUrl != null &&
                                  e.receiptImageUrl!.isNotEmpty)
                              ? LocalImageView(
                                  path: e.receiptImageUrl!,
                                  fit: BoxFit.cover,
                                  fallback: const Icon(
                                      Icons.receipt_long_rounded,
                                      color: AppColors.primary),
                                )
                              : const Icon(Icons.receipt_long_rounded,
                                  color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 14)),
                            const SizedBox(height: 3),
                            Text(
                              '${AppFormatters.timeWib(e.expenseDate)} • Kas Tunai',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '-${AppFormatters.rupiah(e.amount)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined,
                            color: AppColors.primary, size: 20),
                        onPressed: () => _startEdit(e),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: AppColors.danger, size: 20),
                        onPressed: () async {
                          final ok = await showConfirmDeleteDialog(
                            context,
                            title: 'Hapus Pengeluaran?',
                            message: 'Catatan "${e.title}" akan dihapus.',
                          );
                          if (ok && mounted) {
                            await provider.deleteExpense(e.id);
                          }
                        },
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}



