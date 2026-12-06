import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../core/utils/formatters.dart';
import '../models/finance_and_log_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import 'file_saver_web.dart' if (dart.library.io) 'file_saver_io.dart';

class ExportService {
  static Border get _thinBorder => Border(borderStyle: BorderStyle.Thin);

  static CellStyle get _headerStyle => CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#B45309'),
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        bold: true,
        horizontalAlign: HorizontalAlign.Center,
        verticalAlign: VerticalAlign.Center,
        leftBorder: _thinBorder,
        rightBorder: _thinBorder,
        topBorder: _thinBorder,
        bottomBorder: _thinBorder,
      );

  static CellStyle _dataStyle({
    HorizontalAlign align = HorizontalAlign.Left,
    bool bold = false,
    String? bgHex,
  }) =>
      CellStyle(
        backgroundColorHex:
            bgHex != null ? ExcelColor.fromHexString(bgHex) : ExcelColor.none,
        bold: bold,
        horizontalAlign: align,
        verticalAlign: VerticalAlign.Center,
        leftBorder: _thinBorder,
        rightBorder: _thinBorder,
        topBorder: _thinBorder,
        bottomBorder: _thinBorder,
      );

  static void _styleRow(
    Sheet sheet,
    int rowIndex,
    int colCount,
    CellStyle style,
  ) {
    for (int c = 0; c < colCount; c++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: rowIndex))
          .cellStyle = style;
    }
  }

  static Future<String> exportExcelReport({
    required String periodLabel,
    required double totalRevenue,
    required double totalExpense,
    required double tunaiBalance,
    required double transferBalance,
    required List<TransactionModel> transactions,
    required List<ExpenseModel> expenses,
    List<ProductModel> products = const [],
  }) async {
    final excel = Excel.createExcel();
    const sheetName = 'Laporan_Rumah_Ibu_Cake';
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];

    // Atur lebar kolom agar tidak ada teks terpotong
    sheet.setColumnWidth(0, 22); // Tanggal
    sheet.setColumnWidth(1, 34); // Produk Ready
    sheet.setColumnWidth(2, 18); // Harga
    sheet.setColumnWidth(3, 24); // Jumlah Produk Terjual
    sheet.setColumnWidth(4, 24); // Keterangan (Tunai / QRIS)

    int r = 0;
    sheet.appendRow([TextCellValue('LAPORAN PENJUALAN & KEUANGAN - RUMAH IBU CAKE')]);
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r))
        .cellStyle = CellStyle(bold: true, fontSize: 13);
    r++;

    sheet.appendRow([
      TextCellValue('Periode: $periodLabel'),
      TextCellValue('Dicetak: ${AppFormatters.dateFull(DateTime.now())} ${AppFormatters.timeWib(DateTime.now())}'),
    ]);
    r++;

    sheet.appendRow([TextCellValue('')]);
    r++;

    // TABEL 1: LAPORAN PENJUALAN PRODUK (Format Kolom Sesuai Permintaan)
    sheet.appendRow([
      TextCellValue('Tanggal'),
      TextCellValue('Produk Ready'),
      TextCellValue('Harga'),
      TextCellValue('Jumlah Produk Terjual'),
      TextCellValue('Keterangan'),
    ]);
    _styleRow(sheet, r, 5, _headerStyle);
    r++;

    final stockLookup = <int, int>{for (final p in products) p.id: p.stock};
    int totalQtySold = 0;

    if (transactions.isEmpty) {
      sheet.appendRow([
        TextCellValue(AppFormatters.dateShort(DateTime.now())),
        TextCellValue('Belum ada produk terjual pada periode ini'),
        TextCellValue('Rp 0'),
        IntCellValue(0),
        TextCellValue('-'),
      ]);
      _styleRow(sheet, r, 5, _dataStyle());
      r++;
    } else {
      for (final tx in transactions) {
        final methodLabel = tx.paymentMethod == PaymentMethod.tunai
            ? 'Tunai'
            : 'QRIS';
        for (final item in tx.items) {
          final readyStock = stockLookup[item.productId];
          final productReadyLabel = readyStock != null
              ? '${item.productName} (Stok Ready: $readyStock)'
              : item.productName;
          totalQtySold += item.quantity;

          sheet.appendRow([
            TextCellValue(
                '${AppFormatters.dateShort(tx.createdAt)} ${AppFormatters.timeWib(tx.createdAt)}'),
            TextCellValue(productReadyLabel),
            TextCellValue(AppFormatters.rupiah(item.unitPrice)),
            IntCellValue(item.quantity),
            TextCellValue(methodLabel),
          ]);
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r))
              .cellStyle = _dataStyle(align: HorizontalAlign.Center);
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r))
              .cellStyle = _dataStyle(align: HorizontalAlign.Left);
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: r))
              .cellStyle = _dataStyle(align: HorizontalAlign.Right);
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: r))
              .cellStyle = _dataStyle(align: HorizontalAlign.Center);
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: r))
              .cellStyle = _dataStyle(align: HorizontalAlign.Center);
          r++;
        }
      }
    }

    // Baris Total Tabel Penjualan
    sheet.appendRow([
      TextCellValue('TOTAL PENJUALAN'),
      TextCellValue('${transactions.length} Transaksi'),
      TextCellValue(AppFormatters.rupiah(totalRevenue)),
      IntCellValue(totalQtySold),
      TextCellValue('Tunai & QRIS'),
    ]);
    _styleRow(
      sheet,
      r,
      5,
      _dataStyle(
        align: HorizontalAlign.Center,
        bold: true,
        bgHex: '#FEF3C7',
      ),
    );
    r += 2;
    sheet.appendRow([TextCellValue('')]);

    // TABEL 2: RINGKASAN LABA RUGI & SALDO KAS
    sheet.appendRow([
      TextCellValue('Komponen Keuangan'),
      TextCellValue('Keterangan'),
      TextCellValue('Nominal'),
    ]);
    _styleRow(sheet, r, 3, _headerStyle);
    r++;

    final summaryRows = [
      ['Total Omzet Pendapatan', 'Pemasukan penjualan bersih', AppFormatters.rupiah(totalRevenue)],
      ['Total Pengeluaran', '${expenses.length} catatan kas keluar', AppFormatters.rupiah(totalExpense)],
      ['Laba Bersih Toko', 'Omzet dikurangi pengeluaran', AppFormatters.rupiah(totalRevenue - totalExpense)],
      ['Saldo Kas Tunai', 'Posisi kas fisik laci/toko', AppFormatters.rupiah(tunaiBalance)],
      ['Saldo Rekening / QRIS', 'Posisi saldo non-tunai', AppFormatters.rupiah(transferBalance)],
    ];

    for (final row in summaryRows) {
      sheet.appendRow([
        TextCellValue(row[0]),
        TextCellValue(row[1]),
        TextCellValue(row[2]),
      ]);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: r))
          .cellStyle = _dataStyle(bold: true);
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: r))
          .cellStyle = _dataStyle();
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: r))
          .cellStyle = _dataStyle(align: HorizontalAlign.Right, bold: true);
      r++;
    }

    final filename =
        'Laporan_IbuCake_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final bytes = excel.encode();
    if (bytes != null) {
      return saveAndOpenBytes(
        bytes,
        filename,
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
    }
    return filename;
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
              headers: ['Tanggal', 'Produk', 'Jumlah', 'Keterangan', 'Total'],
              data: transactions
                  .expand((t) => t.items.map((it) => [
                        AppFormatters.dateShort(t.createdAt),
                        it.productName,
                        '${it.quantity}',
                        t.paymentMethod == PaymentMethod.tunai ? 'Tunai' : 'QRIS',
                        AppFormatters.rupiah(it.subtotal),
                      ]))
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
              headers: ['Keterangan', 'Metode', 'Nominal'],
              data: expenses
                  .map((e) => [
                        e.title,
                        e.paymentMethod.label,
                        AppFormatters.rupiah(e.amount),
                      ])
                  .toList(),
            ),
        ],
      ),
    );

    final filename =
        'Laporan_IbuCake_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final bytes = await pdf.save();
    return saveAndOpenBytes(bytes, filename, 'application/pdf');
  }
}
