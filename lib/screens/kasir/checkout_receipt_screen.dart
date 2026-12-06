import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/common_cards.dart';
import 'calculator_screen.dart';

class CheckoutReceiptScreen extends StatefulWidget {
  const CheckoutReceiptScreen({super.key});

  @override
  State<CheckoutReceiptScreen> createState() => _CheckoutReceiptScreenState();
}

class _CheckoutReceiptScreenState extends State<CheckoutReceiptScreen> {
  PaymentMethod _method = PaymentMethod.tunai;
  final TextEditingController _cashCtrl = TextEditingController();
  TransactionModel? _completedTx;

  @override
  void initState() {
    super.initState();
    final total = context.read<AppProvider>().cartSubtotal;
    _cashCtrl.text = total.toStringAsFixed(0);
  }

  double get _cashInput =>
      double.tryParse(_cashCtrl.text.replaceAll('.', '').trim()) ?? 0;

  Future<void> _openCalculator(double total) async {
    final result = await Navigator.push<double>(
      context,
      MaterialPageRoute(
        builder: (_) => CalculatorScreen(initialBill: total, isChangeMode: true),
      ),
    );
    if (result != null && result > 0) {
      setState(() => _cashCtrl.text = result.toStringAsFixed(0));
    }
  }

  Future<void> _processPayment() async {
    final provider = context.read<AppProvider>();
    final tx = await provider.checkout(
      paymentMethod: _method,
      cashReceived: _cashInput,
    );
    if (!mounted) return;
    if (tx == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Gagal memproses transaksi'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    setState(() => _completedTx = tx);
  }

  @override
  void dispose() {
    _cashCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_completedTx != null) {
      return _buildReceiptView(_completedTx!);
    }

    final provider = context.watch<AppProvider>();
    final total = provider.cartSubtotal;
    final change = _cashInput - total;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pembayaran Pesanan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SoftHighlightCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Pembayaran',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(
                        AppFormatters.rupiah(total),
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  StatusPillBadge(text: '${provider.cartTotalItems} item'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Daftar Item Keranjang
            const Text('Rincian Item',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: provider.cart
                      .map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(
                                        '${item.quantity} x ${AppFormatters.rupiah(item.product.price)}',
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppFormatters.rupiah(item.subtotal),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.danger, size: 20),
                                  onPressed: () {
                                    provider.removeFromCart(item.product.id);
                                    if (provider.cart.isEmpty) {
                                      Navigator.pop(context);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Pilih Metode Pembayaran
            const Text('Metode Pembayaran',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            DualPillSwitcher(
              leftLabel: 'Tunai',
              leftIcon: Icons.payments_outlined,
              rightLabel: 'QRIS / Transfer',
              rightIcon: Icons.qr_code_2_rounded,
              selectedIndex: _method == PaymentMethod.tunai ? 0 : 1,
              onChanged: (idx) {
                setState(() {
                  _method = idx == 0
                      ? PaymentMethod.tunai
                      : PaymentMethod.qrisTransfer;
                });
              },
            ),
            const SizedBox(height: 16),

            if (_method == PaymentMethod.tunai) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Uang Pelanggan (Tunai)',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.textPrimary)),
                  TextButton.icon(
                    onPressed: () => _openCalculator(total),
                    icon: const Icon(Icons.calculate_outlined,
                        size: 18, color: AppColors.primary),
                    label: const Text('Buka Kalkulator',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              TextField(
                controller: _cashCtrl,
                keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsSeparatorInputFormatter()],
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  hintText: 'Masukkan nominal uang tunai',
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('Uang Pas'),
                    onPressed: () => setState(
                        () => _cashCtrl.text = total.toStringAsFixed(0)),
                  ),
                  ActionChip(
                    label: const Text('Rp 50.000'),
                    onPressed: () =>
                        setState(() => _cashCtrl.text = '50000'),
                  ),
                  ActionChip(
                    label: const Text('Rp 100.000'),
                    onPressed: () =>
                        setState(() => _cashCtrl.text = '100000'),
                  ),
                  ActionChip(
                    label: const Text('Rp 200.000'),
                    onPressed: () =>
                        setState(() => _cashCtrl.text = '200000'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: change >= 0
                      ? AppColors.successLight
                      : AppColors.dangerLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      change >= 0 ? 'Kembalian Pelanggan' : 'Uang Kurang',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color:
                            change >= 0 ? AppColors.success : AppColors.danger,
                      ),
                    ),
                    Text(
                      AppFormatters.rupiah(change.abs()),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color:
                            change >= 0 ? AppColors.success : AppColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              SoftHighlightCard(
                child: Column(
                  children: [
                    const Icon(Icons.qr_code_scanner_rounded,
                        size: 56, color: AppColors.primary),
                    const SizedBox(height: 8),
                    const Text(
                      'Pembayaran Non-Tunai (QRIS / Transfer Bank)',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pastikan dana ${AppFormatters.rupiah(total)} sudah masuk sebelum menyelesaikan transaksi.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: provider.isSubmitting ? null : _processPayment,
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text(provider.isSubmitting
                  ? 'Menyimpan Transaksi...'
                  : 'Selesaikan Transaksi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReceiptView(TransactionModel tx) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Bukti Transaksi'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: AppColors.successLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_rounded,
                          color: AppColors.success, size: 32),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Transaksi Berhasil',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary),
                    ),
                    Text(
                      'Rumah Ibu Cake • ${tx.invoiceNumber}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    _receiptRow('Waktu',
                        '${AppFormatters.dateShort(tx.createdAt)} • ${AppFormatters.timeWib(tx.createdAt)}'),
                    _receiptRow('Kasir', tx.cashierName),
                    _receiptRow('Metode Bayar', tx.paymentMethod.label),
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    ...tx.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                    '${item.quantity}x ${item.productName}'),
                              ),
                              Text(
                                AppFormatters.rupiah(item.subtotal),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        )),
                    const Divider(),
                    const SizedBox(height: 10),
                    _receiptRow(
                        'Total Tagihan', AppFormatters.rupiah(tx.totalAmount),
                        bold: true),
                    _receiptRow(
                        'Dibayar', AppFormatters.rupiah(tx.cashReceived)),
                    _receiptRow(
                        'Kembalian', AppFormatters.rupiah(tx.changeAmount),
                        highlight: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Kembali ke Kasir POS'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value,
      {bool bold = false, bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
          Text(
            value,
            style: TextStyle(
              fontSize: bold || highlight ? 15 : 13,
              fontWeight: bold || highlight ? FontWeight.w800 : FontWeight.w600,
              color: highlight ? AppColors.success : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

