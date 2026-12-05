import 'dart:io';
import 'package:excel/excel.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../core/utils/formatters.dart';
import '../models/finance_and_log_model.dart';
import '../models/transaction_model.dart';

class ExportService {
  static Future<String> exportExcelReport({
    required String periodLabel,
    required double totalRevenue,
    required double totalExpense,
    required double tunaiBalance,
    required double transferBalance,
    required List<TransactionModel> transactions,
    required List<ExpenseModel> expenses,
  }) async {
    final excel = Excel.createExcel();
    const sheetName = 'Laporan_Rumah_Ibu_Cake';
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];

    // Bagian 1: Ringkasan Laporan (1 Worksheet)
    sheet.appendRow([TextCellValue('LAPORAN KEUANGAN & AKTIVITAS - RUMAH IBU CAKE')]);
    sheet.appendRow([TextCellValue('Periode Laporan'), TextCellValue(periodLabel)]);
    sheet.appendRow([
      TextCellValue('Tanggal Cetak'),
      TextCellValue('${AppFormatters.dateFull(DateTime.now())} ${AppFormatters.timeWib(DateTime.now())}')
    ]);
    sheet.appendRow([TextCellValue('')]);
    sheet.appendRow([TextCellValue('RINGKASAN LABA RUGI & SALDO'), TextCellValue('NOMINAL')]);
    sheet.appendRow([TextCellValue('Total Omzet Pendapatan'), TextCellValue(AppFormatters.rupiah(totalRevenue))]);
    sheet.appendRow([TextCellValue('Total Beban & Pengeluaran'), TextCellValue(AppFormatters.rupiah(totalExpense))]);
    sheet.appendRow([TextCellValue('Laba Bersih Toko'), TextCellValue(AppFormatters.rupiah(totalRevenue - totalExpense))]);
    sheet.appendRow([TextCellValue('Saldo Kas Tunai'), TextCellValue(AppFormatters.rupiah(tunaiBalance))]);
    sheet.appendRow([TextCellValue('Saldo Rekening / Transfer'), TextCellValue(AppFormatters.rupiah(transferBalance))]);
    sheet.appendRow([TextCellValue('')]);

    // Bagian 2: Detail Aktivitas Penjualan
    sheet.appendRow([TextCellValue('DETAIL AKTIVITAS TRANSAKSI PENJUALAN')]);
    sheet.appendRow([
      TextCellValue('ID Transaksi'),
      TextCellValue('Waktu'),
      TextCellValue('Kasir'),
      TextCellValue('Detail Produk Terjual'),
      TextCellValue('Metode Pembayaran'),
      TextCellValue('Total'),
    ]);
    if (transactions.isEmpty) {
      sheet.appendRow([TextCellValue('Belum ada transaksi pada periode ini')]);
    } else {
      for (final tx in transactions) {
        sheet.appendRow([
          TextCellValue(tx.invoiceNumber),
          TextCellValue('${AppFormatters.dateShort(tx.createdAt)} ${AppFormatters.timeWib(tx.createdAt)}'),
          TextCellValue(tx.cashierName),
          TextCellValue(tx.itemsSummary),
          TextCellValue(tx.paymentMethod.label),
          TextCellValue(AppFormatters.rupiah(tx.totalAmount)),
        ]);
      }
    }
    sheet.appendRow([TextCellValue('')]);

    // Bagian 3: Detail Aktivitas Pengeluaran
    sheet.appendRow([TextCellValue('DETAIL AKTIVITAS PENGELUARAN OPERASIONAL')]);
    sheet.appendRow([
      TextCellValue('Waktu'),
      TextCellValue('Kategori'),
      TextCellValue('Keterangan'),
      TextCellValue('Metode Pembayaran'),
      TextCellValue('Dicatat Oleh'),
      TextCellValue('Nominal'),
    ]);
    if (expenses.isEmpty) {
      sheet.appendRow([TextCellValue('Belum ada pengeluaran pada periode ini')]);
    } else {
      for (final e in expenses) {
        sheet.appendRow([
          TextCellValue('${AppFormatters.dateShort(e.expenseDate)} ${AppFormatters.timeWib(e.expenseDate)}'),
          TextCellValue(e.category),
          TextCellValue(e.title),
          TextCellValue(e.paymentMethod.label),
          TextCellValue(e.userName),
          TextCellValue(AppFormatters.rupiah(e.amount)),
        ]);
      }
    }

    final dir = await getApplicationDocumentsDirectory();
    final filePath =
        '${dir.path}/Laporan_IbuCake_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final bytes = excel.encode();
    if (bytes != null) {
      final file = File(filePath);
      await file.writeAsBytes(bytes, flush: true);
      await OpenFilex.open(filePath);
    }
    return filePath;
  }

  static Future<String> exportPdfReport({
    required String periodLabel,
    required double totalRevenue,
    required double totalExpense,
    required double tunaiBalance,
    required double transferBalance,
    required List<TransactionModel> transactions,
    required List<ExpenseModel> expenses,
  }) async {
    final pdf = pw.Document();
    final netProfit = totalRevenue - totalExpense;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            'RUMAH IBU CAKE - LAPORAN LABA RUGI & OPERASIONAL',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text('Periode: $periodLabel • Dicetak: ${AppFormatters.dateFull(DateTime.now())}'),
          pw.Divider(height: 20),
          pw.Text('1. Ringkasan Keuangan',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Komponen', 'Nilai'],
            data: [
              ['Total Omzet Pendapatan', AppFormatters.rupiah(totalRevenue)],
              ['Total Beban & Pengeluaran', AppFormatters.rupiah(totalExpense)],
              ['Laba Bersih Toko', AppFormatters.rupiah(netProfit)],
              ['Saldo Kas Tunai', AppFormatters.rupiah(tunaiBalance)],
              ['Saldo Rekening / Transfer', AppFormatters.rupiah(transferBalance)],
            ],
          ),
          pw.SizedBox(height: 18),
          pw.Text('2. Rincian Transaksi Penjualan (${transactions.length})',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          if (transactions.isEmpty)
            pw.Text('Tidak ada data transaksi.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['ID', 'Waktu', 'Produk', 'Metode', 'Total'],
              data: transactions
                  .map((t) => [
                        t.invoiceNumber,
                        AppFormatters.timeWib(t.createdAt),
                        t.itemsSummary,
                        t.paymentMethod.label,
                        AppFormatters.rupiah(t.totalAmount),
                      ])
                  .toList(),
            ),
          pw.SizedBox(height: 18),
          pw.Text('3. Rincian Pengeluaran (${expenses.length})',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),
          if (expenses.isEmpty)
            pw.Text('Tidak ada data pengeluaran.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Kategori', 'Keterangan', 'Metode', 'Nominal'],
              data: expenses
                  .map((e) => [
                        e.category,
                        e.title,
                        e.paymentMethod.label,
                        AppFormatters.rupiah(e.amount),
                      ])
                  .toList(),
            ),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final filePath =
        '${dir.path}/Laporan_IbuCake_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save(), flush: true);
    await OpenFilex.open(filePath);
    return filePath;
  }
}
