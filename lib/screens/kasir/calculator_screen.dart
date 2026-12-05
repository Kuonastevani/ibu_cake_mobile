import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';

class CalculatorScreen extends StatefulWidget {
  final double initialBill;
  final bool isChangeMode;

  const CalculatorScreen({
    super.key,
    this.initialBill = 0,
    this.isChangeMode = true,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late bool _changeMode;
  late double _totalBill;
  String _expression = '0';

  @override
  void initState() {
    super.initState();
    _changeMode = widget.isChangeMode;
    _totalBill = widget.initialBill;
  }

  double get _evaluatedValue {
    try {
      String expr = _expression.replaceAll('×', '*').replaceAll(' ', '');
      if (expr.isEmpty) return 0;
      if (expr.endsWith('+') || expr.endsWith('-') || expr.endsWith('*')) {
        expr = expr.substring(0, expr.length - 1);
      }
      // Evaluasi sederhana +, -, *
      final addParts = expr.split('+');
      double total = 0;
      for (final part in addParts) {
        final subParts = part.split('-');
        double subTotal = _evalMul(subParts[0]);
        for (int i = 1; i < subParts.length; i++) {
          subTotal -= _evalMul(subParts[i]);
        }
        total += subTotal;
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  double _evalMul(String s) {
    if (s.isEmpty) return 0;
    final parts = s.split('*');
    double res = 1;
    for (final p in parts) {
      res *= double.tryParse(p) ?? 0;
    }
    return res;
  }

  void _onKeyTap(String key) {
    setState(() {
      if (key == 'C') {
        _expression = '0';
      } else if (key == 'CE') {
        if (_expression.length > 1) {
          _expression = _expression.substring(0, _expression.length - 1);
        } else {
          _expression = '0';
        }
      } else if (key == '=') {
        _expression = _evaluatedValue.toStringAsFixed(0);
      } else if (key == 'Uang Pas') {
        _expression = _totalBill.toStringAsFixed(0);
      } else if (key == '50.000') {
        _expression = '50000';
      } else if (key == '100.000') {
        _expression = '100000';
      } else if (key == '200.000') {
        _expression = '200000';
      } else if (['+', '-', '×'].contains(key)) {
        if (['+', '-', '×']
            .contains(_expression[_expression.length - 1])) {
          _expression =
              _expression.substring(0, _expression.length - 1) + key;
        } else {
          _expression += key;
        }
      } else {
        if (_expression == '0') {
          _expression = key == '00' ? '0' : key;
        } else {
          _expression += key;
        }
      }
    });
  }

  Future<void> _editTotalBill() async {
    final ctrl = TextEditingController(
        text: _totalBill > 0 ? _totalBill.toStringAsFixed(0) : '');
    final res = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Total Tagihan'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(prefixText: 'Rp '),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(ctrl.text) ?? 0),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (res != null) setState(() => _totalBill = res);
  }

  @override
  Widget build(BuildContext context) {
    final received = _evaluatedValue;
    final diff = received - _totalBill;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
            _changeMode ? 'Kalkulator Kembalian' : 'Kalkulator Umum'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _changeMode = !_changeMode),
            icon: const Icon(Icons.swap_horiz_rounded,
                size: 18, color: AppColors.primary),
            label: Text(
              _changeMode ? 'Mode Umum' : 'Mode Kembalian',
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_changeMode) ...[
              // Total Tagihan Card
              InkWell(
                onTap: _editTotalBill,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'TOTAL TAGIHAN • ketuk untuk ubah',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary),
                          ),
                          Icon(Icons.edit_outlined,
                              size: 15, color: AppColors.primary),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppFormatters.number(_totalBill),
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Uang Diterima / Input Ekspresi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _changeMode ? 'UANG DITERIMA' : 'INPUT PERHITUNGAN',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _expression,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Selisih / Hasil Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _changeMode
                        ? 'SELISIH DENGAN TAGIHAN • Rp'
                        : 'HASIL PERHITUNGAN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: (!_changeMode || diff >= 0)
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppFormatters.number(_changeMode ? diff : received),
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: (!_changeMode || diff >= 0)
                          ? AppColors.success
                          : AppColors.danger,
                    ),
                  ),
                  if (_changeMode) ...[
                    const SizedBox(height: 2),
                    Text(
                      diff < 0
                          ? 'Nilai negatif berarti uang belum cukup'
                          : 'Uang mencukupi untuk pembayaran',
                      style: TextStyle(
                        fontSize: 11,
                        color: diff < 0 ? AppColors.danger : AppColors.success,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (_changeMode) ...[
              Row(
                children: ['Uang Pas', '50.000', '100.000', '200.000']
                    .map((label) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surface,
                                side: const BorderSide(color: AppColors.border),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () => _onKeyTap(label),
                              child: Text(
                                label,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary),
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
            ],

            // Keypad Grid 4x4 sesuai Figma
            ...[
              ['7', '8', '9', 'C'],
              ['4', '5', '6', 'CE'],
              ['1', '2', '3', '+'],
              ['0', '00', '-', '×'],
            ].map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: row
                      .map(
                        (k) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: InkWell(
                              onTap: () => _onKeyTap(k),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 52,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Text(
                                  k,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),

            // Tombol '=' penuh
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _onKeyTap('='),
                child: const Text('=', style: TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(height: 10),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Masukkan nominal atau hitung dengan +, −, ×.\nCE: hapus angka • C: mulai ulang.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, received),
              child: const Text('Terapkan & Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}
