import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/cloudinary_service.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/common_cards.dart';
import '../../widgets/local_image_view.dart';

class ProductStockScreen extends StatefulWidget {
  final int initialTab;
  const ProductStockScreen({super.key, this.initialTab = 0});

  @override
  State<ProductStockScreen> createState() => _ProductStockScreenState();
}

class _ProductStockScreenState extends State<ProductStockScreen> {
  late int _tab;
  String _searchQuery = '';
  String _stockFilter = 'Semua';
  bool _isSyncingProducts = false;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppProvider>().syncAll();
    });
  }

  Future<void> _showProductFormSheet({ProductModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
      text: existing != null
          ? ThousandsSeparatorInputFormatter.formatDigits(
              existing.price.toStringAsFixed(0))
          : '',
    );
    final stockCtrl = TextEditingController(
      text: existing != null ? '${existing.stock}' : '10',
    );
    String? existingUrl =
        (existing?.imageUrl != null && !existing!.imageUrl!.startsWith('blob:'))
            ? existing.imageUrl
            : null;
    Uint8List? pickedBytes;
    String pickedFilename = 'product.jpg';
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 22,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          existing == null
                              ? 'Tambah Produk Baru'
                              : 'Edit Detail Produk',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          existing == null
                              ? 'Lengkapi nama, harga jual, stok awal, dan foto kue.'
                              : 'Perbarui informasi produk di katalog kasir.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: isSaving ? null : () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Kartu Preview & Unggah Foto Produk
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: 76,
                          height: 76,
                          color: Colors.white,
                          child: pickedBytes != null
                              ? Image.memory(
                                  pickedBytes!,
                                  width: 76,
                                  height: 76,
                                  fit: BoxFit.cover,
                                )
                              : LocalImageView(
                                  path: existingUrl,
                                  width: 76,
                                  height: 76,
                                  fit: BoxFit.cover,
                                  fallback: const Icon(
                                    Icons.cake_rounded,
                                    color: AppColors.primary,
                                    size: 32,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Foto Produk',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Gunakan foto produk yang jelas agar mudah dikenali kasir.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 36,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  backgroundColor: Colors.white,
                                  side:
                                      const BorderSide(color: AppColors.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: isSaving
                                    ? null
                                    : () async {
                                        final picked =
                                            await ImagePicker().pickImage(
                                          source: ImageSource.gallery,
                                          maxWidth: 800,
                                          imageQuality: 80,
                                        );
                                        if (picked != null) {
                                          final bytes =
                                              await picked.readAsBytes();
                                          setModalState(() {
                                            pickedBytes = bytes;
                                            pickedFilename = picked.name;
                                          });
                                        }
                                      },
                                icon: const Icon(Icons.photo_camera_outlined,
                                    size: 16, color: AppColors.primary),
                                label: Text(
                                  (pickedBytes != null || existingUrl != null)
                                      ? 'Ganti Foto'
                                      : 'Pilih Foto',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'Nama Produk *',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Bolu Gulung Pandan Keju',
                    prefixIcon: Icon(Icons.bakery_dining_outlined),
                  ),
                ),
                const SizedBox(height: 14),

                // Baris Sejajar Harga Jual & Stok Tersedia
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Harga Jual *',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              ThousandsSeparatorInputFormatter()
                            ],
                            decoration: const InputDecoration(
                              prefixText: 'Rp ',
                              hintText: '35.000',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stok Ready *',
                            style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: stockCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              suffixText: 'unit',
                              hintText: '10',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        onPressed:
                            isSaving ? null : () => Navigator.pop(ctx),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final name = nameCtrl.text.trim();
                                final price =
                                    ThousandsSeparatorInputFormatter.parseValue(
                                        priceCtrl.text);
                                final stock =
                                    int.tryParse(stockCtrl.text.trim()) ?? -1;
                                if (name.isEmpty || price <= 0 || stock < 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Lengkapi nama, harga valid, dan jumlah stok.'),
                                      backgroundColor: AppColors.danger,
                                    ),
                                  );
                                  return;
                                }

                                setModalState(() => isSaving = true);
                                final provider = context.read<AppProvider>();
                                final messenger = ScaffoldMessenger.of(context);

                                try {
                                  String? finalImageUrl = existingUrl;
                                  if (pickedBytes != null) {
                                    finalImageUrl =
                                        await CloudinaryService.uploadImage(
                                      bytes: pickedBytes!,
                                      filename: pickedFilename,
                                      folder: 'ibu_cake/products',
                                    );
                                  }

                                  if (existing == null) {
                                    await provider.addProduct(
                                      name: name,
                                      price: price,
                                      stock: stock,
                                      imageUrl: finalImageUrl,
                                    );
                                  } else {
                                    await provider.updateProduct(
                                      id: existing.id,
                                      name: name,
                                      price: price,
                                      stock: stock,
                                      imageUrl: finalImageUrl,
                                    );
                                  }
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(existing == null
                                          ? 'Produk baru berhasil ditambahkan.'
                                          : 'Perubahan produk berhasil disimpan.'),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                } catch (e) {
                                  setModalState(() => isSaving = false);
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content:
                                          Text('Gagal menyimpan produk: $e'),
                                      backgroundColor: AppColors.danger,
                                    ),
                                  );
                                }
                              },
                        icon: isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_rounded),
                        label: Text(
                          isSaving
                              ? 'Menyimpan...'
                              : (existing == null
                                  ? 'Simpan Produk'
                                  : 'Simpan Perubahan'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showStockAdjustSheet(ProductModel product) async {
    bool isAdd = true;
    final qtyCtrl = TextEditingController(text: '5');
    final noteCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final parsedQty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
          final previewStock = isAdd
              ? product.stock + parsedQty
              : (product.stock - parsedQty).clamp(0, 999999);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Ubah Stok: ${product.name}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      StatusPillBadge(
                        text: '${product.stock} → $previewStock unit',
                        backgroundColor: AppColors.primaryLight,
                        textColor: AppColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setSheet(() => isAdd = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: isAdd
                                  ? AppColors.success
                                  : AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_circle_outline_rounded,
                                    size: 18,
                                    color: isAdd
                                        ? Colors.white
                                        : AppColors.textPrimary),
                                const SizedBox(width: 6),
                                Text(
                                  'Tambah Stok',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: isAdd
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setSheet(() => isAdd = false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: !isAdd
                                  ? AppColors.danger
                                  : AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.remove_circle_outline_rounded,
                                    size: 18,
                                    color: !isAdd
                                        ? Colors.white
                                        : AppColors.textPrimary),
                                const SizedBox(width: 6),
                                Text(
                                  'Kurangi Stok',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: !isAdd
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text('Jumlah Unit *',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setSheet(() {}),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800),
                    decoration: const InputDecoration(
                      fillColor: AppColors.surfaceSoft,
                      suffixText: 'unit',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [1, 5, 10, 20].map((preset) {
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: preset == 20 ? 0 : 8),
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              backgroundColor: AppColors.surfaceSoft,
                              side: const BorderSide(color: AppColors.border),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              qtyCtrl.text = '$preset';
                              setSheet(() {});
                            },
                            child: Text(
                              '$preset unit',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Text('Catatan Mutasi (Opsional)',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      fillColor: AppColors.surfaceSoft,
                      hintText: 'Contoh: Produksi pagi / Kue rusak',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25)),
                          ),
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final q = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                            if (q <= 0) return;
                            await context.read<AppProvider>().adjustStock(
                                  productId: product.id,
                                  delta: isAdd ? q : -q,
                                  note: noteCtrl.text,
                                );
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Terapkan Stok'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleSyncProducts() async {
    if (_isSyncingProducts) return;
    setState(() => _isSyncingProducts = true);
    try {
      final provider = context.read<AppProvider>();
      await provider.refreshProducts();
      if (!mounted) return;
      final count = provider.products.length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produk berhasil disinkronkan ($count item).'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal sinkronkan produk: $msg'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSyncingProducts = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final products = _searchQuery.trim().isEmpty
        ? provider.products
        : provider.products
            .where((p) =>
                p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
    final movements = provider.stockMovements;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kelola Produk & Stok'),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan Produk',
            onPressed: _isSyncingProducts ? null : _handleSyncProducts,
            icon: _isSyncingProducts
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () => _showProductFormSheet(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Produk Baru',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: DualPillSwitcher(
              leftLabel: 'Katalog Produk',
              leftIcon: Icons.bakery_dining_outlined,
              rightLabel: 'Stok & Mutasi',
              rightIcon: Icons.inventory_2_outlined,
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
          if (_tab == 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Cari nama kue di katalog...',
                ),
              ),
            ),
          Expanded(
            child: _tab == 0
                ? ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: products.length,
                    itemBuilder: (ctx, i) {
                      final p = products[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  color: AppColors.surfaceSoft,
                                  child: (p.imageUrl != null &&
                                          p.imageUrl!.isNotEmpty)
                                      ? LocalImageView(
                                          path: p.imageUrl!,
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          fallback: const Icon(
                                            Icons.cake_rounded,
                                            color: AppColors.primary,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.cake_rounded,
                                          color: AppColors.primary,
                                        ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text(
                                          AppFormatters.rupiah(p.price),
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        StatusPillBadge(
                                          text: 'Stok ${p.stock}',
                                          backgroundColor: p.stock <= 0
                                              ? AppColors.dangerLight
                                              : p.stock <= 5
                                                  ? AppColors.warningLight
                                                  : AppColors.successLight,
                                          textColor: p.stock <= 0
                                              ? AppColors.danger
                                              : p.stock <= 5
                                                  ? AppColors.warning
                                                  : AppColors.success,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit Produk',
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.primary, size: 21),
                                onPressed: () =>
                                    _showProductFormSheet(existing: p),
                              ),
                              IconButton(
                                tooltip: 'Hapus Produk',
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.danger, size: 21),
                                onPressed: () async {
                                  final ok = await showConfirmDeleteDialog(
                                    context,
                                    title: 'Hapus Produk?',
                                    message:
                                        'Produk "${p.name}" akan dihapus dari daftar jual.',
                                  );
                                  if (ok && mounted) {
                                    await provider.deleteProduct(p.id);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text('Kontrol Stok Cepat',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      ...products.map((p) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(p.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              subtitle: Text(
                                  'Status: ${p.stock <= 0 ? 'Habis' : p.stock <= 5 ? 'Menipis' : 'Tersedia'}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  StatusPillBadge(
                                    text: '${p.stock} unit',
                                    backgroundColor: p.stock <= 0
                                        ? AppColors.dangerLight
                                        : p.stock <= 5
                                            ? AppColors.warningLight
                                            : AppColors.successLight,
                                    textColor: p.stock <= 0
                                        ? AppColors.danger
                                        : p.stock <= 5
                                            ? AppColors.warning
                                            : AppColors.success,
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(64, 34),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                    ),
                                    onPressed: () => _showStockAdjustSheet(p),
                                    child: const Text('Ubah',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            ),
                          )),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Riwayat Perubahan Stok',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${movements.length} catatan',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: ['Semua', 'Stok Masuk', 'Terjual'].map((f) {
                          final active = _stockFilter == f;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f),
                              selected: active,
                              selectedColor: AppColors.primary,
                              backgroundColor: AppColors.surface,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                              onSelected: (_) =>
                                  setState(() => _stockFilter = f),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      Builder(
                        builder: (context) {
                          final filteredMovements = movements.where((m) {
                            if (_stockFilter == 'Stok Masuk') {
                              return m.quantityChange > 0;
                            }
                            if (_stockFilter == 'Terjual') {
                              return m.quantityChange < 0;
                            }
                            return true;
                          }).toList();

                          if (filteredMovements.isEmpty) {
                            return const EmptyStateView(
                              icon: Icons.history_rounded,
                              title: 'Belum ada catatan mutasi stok',
                              subtitle:
                                  'Perubahan stok dari penjualan maupun restock akan muncul rapi di sini.',
                            );
                          }

                          return Column(
                            children: filteredMovements.map((m) {
                              final isPlus = m.quantityChange > 0;
                              final isSale =
                                  m.movementType.toLowerCase() == 'sale' ||
                                      m.note
                                          .toLowerCase()
                                          .contains('penjualan');
                              final badgeLabel = isPlus
                                  ? 'Stok Masuk'
                                  : (isSale ? 'Terjual' : 'Stok Keluar');
                              final badgeBg = isPlus
                                  ? AppColors.successLight
                                  : AppColors.dangerLight;
                              final badgeColor = isPlus
                                  ? AppColors.success
                                  : AppColors.danger;
                              final deltaStr = isPlus
                                  ? '+${m.quantityChange} unit'
                                  : '${m.quantityChange} unit';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          StatusPillBadge(
                                            text: badgeLabel,
                                            backgroundColor: badgeBg,
                                            textColor: badgeColor,
                                          ),
                                          Text(
                                            '${AppFormatters.dateShort(m.createdAt)} • ${AppFormatters.timeWib(m.createdAt)} WIB',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              m.productName,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            deltaStr,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: badgeColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceSoft,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Stok: ${m.stockBefore} → ${m.stockAfter} unit',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              'Oleh: ${m.userName}',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (m.note.trim().isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Keterangan: ${m.note}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

