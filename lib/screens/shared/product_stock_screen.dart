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
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                Text(
                  existing == null ? 'Tambah Produk Baru' : 'Edit Produk',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Produk *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [ThousandsSeparatorInputFormatter()],
                  decoration: const InputDecoration(
                      labelText: 'Harga Jual *', prefixText: 'Rp '),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Stok Tersedia *', suffixText: 'unit'),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 64,
                        height: 64,
                        color: AppColors.surfaceSoft,
                        child: pickedBytes != null
                            ? Image.memory(
                                pickedBytes!,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                              )
                            : LocalImageView(
                                path: existingUrl,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                fallback: const Icon(Icons.cake_rounded,
                                    color: AppColors.primary, size: 28),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final picked = await ImagePicker().pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 800,
                                  imageQuality: 80,
                                );
                                if (picked != null) {
                                  final bytes = await picked.readAsBytes();
                                  setModalState(() {
                                    pickedBytes = bytes;
                                    pickedFilename = picked.name;
                                  });
                                }
                              },
                        icon: const Icon(Icons.photo_camera_outlined),
                        label: Text(
                          (pickedBytes != null || existingUrl != null)
                              ? 'Ganti Foto Produk'
                              : 'Pilih Foto Produk',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: isSaving
                      ? null
                      : () async {
                          final name = nameCtrl.text.trim();
                          final price =
                              ThousandsSeparatorInputFormatter.parseValue(
                                  priceCtrl.text);
                          final stock =
                              int.tryParse(stockCtrl.text.trim()) ?? -1;
                          if (name.isEmpty || price <= 0 || stock < 0) return;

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
                            await provider.syncAll();
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            setModalState(() => isSaving = false);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Gagal menyimpan produk: $e'),
                                backgroundColor: AppColors.danger,
                              ),
                            );
                          }
                        },
                  child: Text(isSaving
                      ? 'Mengunggah ke Cloud & Menyimpan...'
                      : (existing == null
                          ? 'Simpan Produk'
                          : 'Perbarui Produk')),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
          final previewStock = isAdd
              ? product.stock + qty
              : (product.stock - qty).clamp(0, 99999);

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.inventory_2_rounded,
                            color: AppColors.primary, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'PENYESUAIAN STOK PRODUK',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Stok Saat Ini',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary)),
                            Text('${product.stock} unit',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        const Icon(Icons.arrow_forward_rounded,
                            color: AppColors.primary),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Stok Setelah Diubah',
                                style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary)),
                            Text(
                              '$previewStock unit',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isAdd
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setSheet(() => isAdd = true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isAdd
                                  ? AppColors.success
                                  : AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isAdd
                                    ? AppColors.success
                                    : AppColors.border,
                              ),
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
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !isAdd
                                  ? AppColors.danger
                                  : AppColors.surfaceSoft,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: !isAdd
                                    ? AppColors.danger
                                    : AppColors.border,
                              ),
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final products = provider.products;
    final movements = provider.stockMovements;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kelola Produk & Stok'), actions: [IconButton(tooltip: 'Sinkronkan Produk', icon: const Icon(Icons.refresh_rounded), onPressed: () => context.read<AppProvider>().refreshProducts())]),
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
          Expanded(
            child: _tab == 0
                ? ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: products.length,
                    itemBuilder: (ctx, i) {
                      final p = products[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 50,
                              height: 50,
                              color: AppColors.surfaceSoft,
                              child: (p.imageUrl != null &&
                                      p.imageUrl!.isNotEmpty)
                                  ? LocalImageView(
                                      path: p.imageUrl!,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                      fallback: const Icon(Icons.cake_rounded,
                                          color: AppColors.primary),
                                    )
                                  : const Icon(Icons.cake_rounded,
                                      color: AppColors.primary),
                            ),
                          ),
                          title: Text(p.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                          subtitle: Text(
                            '${AppFormatters.rupiah(p.price)} • Stok: ${p.stock} unit',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    color: AppColors.primary, size: 20),
                                onPressed: () =>
                                    _showProductFormSheet(existing: p),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.danger, size: 20),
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
                      const Text('Riwayat Perubahan Stok',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      if (movements.isEmpty)
                        const EmptyStateView(
                          icon: Icons.history_rounded,
                          title: 'Belum ada mutasi stok',
                          subtitle:
                              'Setiap penjualan dan restock tercatat di sini.',
                        )
                      else
                        ...movements.map((m) => Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(
                                    '${m.productName} (${m.quantityChange >= 0 ? "+${m.quantityChange}" : m.quantityChange})',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13)),
                                subtitle: Text(
                                    '${m.note} • ${m.stockBefore} → ${m.stockAfter} unit\n${AppFormatters.dateShort(m.createdAt)} ${AppFormatters.timeWib(m.createdAt)}'),
                              ),
                            )),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

