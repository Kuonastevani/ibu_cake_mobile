import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/finance_and_log_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common_cards.dart';

class KasirExpenseScreen extends StatefulWidget {
  const KasirExpenseScreen({super.key});

  @override
  State<KasirExpenseScreen> createState() => _KasirExpenseScreenState();
}

class _KasirExpenseScreenState extends State<KasirExpenseScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  String _selectedCategory = 'Bahan Baku';
  PaymentMethod _paymentMethod = PaymentMethod.tunai;
  String? _receiptPath;
  ExpenseModel? _editingExpense;

  final List> _categories = const [
    {'label': 'Bahan Baku', 'icon': Icons.egg_alt_outlined},
    {'label': 'Kemasan', 'icon': Icons.inventory_2_outlined},
    {'label': 'Operasional', 'icon': Icons.bolt_outlined},
    {'label': 'Lainnya', 'icon': Icons.more_horiz_rounded},
  ];

  Future<void> _pickReceiptImage() async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked != null) {
      setState(() => _receiptPath = picked.path);
    }
  }

  Future<void> _saveExpense() async {
    final title = _titleCtrl.text.trim();
    final amount =
        double.tryParse(_amountCtrl.text.replaceAll('.', '').trim()) ?? 0;

    if (title.isEmpty || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Isi nama keperluan dan nominal pengeluaran yang valid.')),
      );
      return;
    }

    final provider = context.read<AppProvider>();
    if (_editingExpense != null) {
      await provider.updateExpense(
        id: _editingExpense!.id,
        title: title,
        category: _selectedCategory,
        amount: amount,
        paymentMethod: _paymentMethod,
        receiptImageUrl: _receiptPath,
      );
      setState(() => _editingExpense = null);
    } else {
      final err = await provider.addExpense(
        title: title,
        category: _selectedCategory,
        amount: amount,
        paymentMethod: _paymentMethod,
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
        content: Text('Catatan pengeluaran tersimpan.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _startEdit(ExpenseModel e) {
    setState(() {
      _editingExpense = e;
      _titleCtrl.text = e.title;
      _amountCtrl.text = e.amount.toStringAsFixed(0);
      _selectedCategory = e.category;
      _paymentMethod = e.paymentMethod;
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
          // Summary Card Total Kas Keluar sesuai Figma #4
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
                        text: '${todayExpenses.length} Pengeluaran Terdata'),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'TOTAL KAS KELUAR',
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
                    Text(
                      'Sesuai nota fisik & kas kecil outlet counter',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Form Catat Pengeluaran Baru sesuai Figma #4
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
                            : 'Catat Pengeluaran Baru',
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
                    'Pilih nominal, kategori, metode bayar, dan lampirkan nota.',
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
                      hintText: 'Contoh: Tepung Terigu 5 kg',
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
                    decoration: const InputDecoration(
                      fillColor: AppColors.surfaceSoft,
                      prefixText: 'Rp  ',
                      hintText: '50000',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Kategori Pengeluaran',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final active = _selectedCategory == cat['label'];
                      return ChoiceChip(
                        selected: active,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceSoft,
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(cat['icon'] as IconData,
                                size: 15,
                                color: active
                                    ? Colors.white
                                    : AppColors.textPrimary),
                            const SizedBox(width: 5),
                            Text(
                              cat['label'] as String,
                              style: TextStyle(
                                color: active
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        onSelected: (_) => setState(
                            () => _selectedCategory = cat['label'] as String),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('Metode Pembayaran',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Tunai'),
                        selected: _paymentMethod == PaymentMethod.tunai,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: _paymentMethod == PaymentMethod.tunai
                              ? Colors.white
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setState(
                            () => _paymentMethod = PaymentMethod.tunai),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Transfer'),
                        selected:
                            _paymentMethod == PaymentMethod.qrisTransfer,
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color:
                              _paymentMethod == PaymentMethod.qrisTransfer
                                  ? Colors.white
                                  : AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setState(() =>
                            _paymentMethod = PaymentMethod.qrisTransfer),
                      ),
                    ],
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
                                : 'Belum ada foto nota',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 13),
                          ),
                          const Text(
                            'Nota terverifikasi counter kasir',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: const [
                              Icon(Icons.camera_alt_outlined,
                                  size: 16, color: AppColors.primary),
                              SizedBox(width: 6),
                              Text(
                                'Ambil / Ganti Foto',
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

          // Daftar Pengeluaran Hari Ini sesuai Figma #4
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('Pengeluaran Hari Ini',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  StatusPillBadge(text: '${todayExpenses.length} Transaksi'),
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
              subtitle: 'Catat pembelian bahan baku atau operasional di form atas.',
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
                          child: e.receiptImageUrl != null &&
                                  File(e.receiptImageUrl!).existsSync()
                              ? Image.file(File(e.receiptImageUrl!),
                                  fit: BoxFit.cover)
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
                            Row(
                              children: [
                                StatusPillBadge(text: e.category),
                                const SizedBox(width: 6),
                                Text(
                                  '${AppFormatters.timeWib(e.expenseDate)} • ${e.paymentMethod.label}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textSecondary),
                                ),
                              ],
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
