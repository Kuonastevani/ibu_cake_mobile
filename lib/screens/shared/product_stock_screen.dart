import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/product_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/common_cards.dart';

class ProductStockScreen extends StatefulWidget {
  final int initialTab;
  const ProductStockScreen({super.key, this.initialTab = 0});

  @override
  State<ProductStockScreen> createState() => _ProductStockScreenState();
}

class _ProductStockScreenState extends State<ProductStockScreen> {
  late int _tabIndex;
  String _query = '';
  bool _onlyLowStock = false;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTab;
  }

  Future<void> _showProductForm({ProductModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final priceCtrl = TextEditingController(
        text: existing != null ? existing.price.toStringAsFixed(0) : '');
    final stockCtrl =
        TextEditingController(text: existing != null ? '${existing.stock}' : '');
    String? imagePath = existing?.imageUrl;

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
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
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
                InkWell(
                  onTap: () async {
                    final picked = await ImagePicker().pickImage(
                        source: ImageSource.gallery, imageQuality: 75);
                    if (picked != null) {
                      setModalState(() => imagePath = picked.path);
                    }
                  },
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: imagePath != null && File(imagePath!).existsSync()
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(File(imagePath!),
                                fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.add_a_photo_outlined,
                                  color: AppColors.primary, size: 28),
                              SizedBox(height: 6),
                              Text('Pilih / Ganti Foto Produk',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Produk *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Harga Jual *', prefixText: 'Rp '),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stockCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah Stok *'),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameCtrl.text.trim();
                    final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                    final stock = int.tryParse(stockCtrl.text.trim()) ?? -1;
                    if (name.isEmpty || price <= 0 || stock < 0) return;

                    final provider = context.read<AppProvider>();
                    if (existing == null) {
                      await provider.addProduct(
                        name: name,
                        price: price,
                        stock: stock,
                        imageUrl: imagePath,
                      );
                    } else {
                      await provider.updateProduct(
                        id: existing.id,
                        name: name,
                        price: price,
                        stock: stock,
                        imageUrl: imagePath,
                      );
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(existing == null
                      ? 'Simpan Produk'
                      : 'Simpan Perubahan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAdjustStockDialog(ProductModel p) async {
    final qtyCtrl = TextEditingController(text: '5');
    final noteCtrl = TextEditingController();
    bool isAdd = true;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('Atur Stok: ${p.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('+ Tambah Stok'),
                    selected: isAdd,
                    onSelected: (_) => setDlgState(() => isAdd = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('- Kurangi Stok'),
                    selected: !isAdd,
                    onSelected: (_) => setDlgState(() => isAdd = false),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah Unit'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                    labelText: 'Keterangan (mis. Produksi pagi / Rusak)'),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(minimumSize: const Size(100, 42)),
              onPressed: () async {
                final val = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                if (val <= 0) return;
                await context.read<AppProvider>().adjustStock(
                      productId: p.id,
                      delta: isAdd ? val : -val,
                      note: noteCtrl.text,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final items = provider.products.where((p) {
      final matchQuery = p.name.toLowerCase().contains(_query.toLowerCase());
      final matchFilter = !_onlyLowStock || p.stock <= 10;
      return matchQuery && matchFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kelola Produk & Stok')),
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              onPressed: () => _showProductForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Produk'),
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
              selectedIndex: _tabIndex,
              onChanged: (i) => setState(() => _tabIndex = i),
            ),
          ),
          if (_tabIndex == 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: const InputDecoration(
                        hintText: 'Cari produk...',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Stok Menipis'),
                    selected: _onlyLowStock,
                    onSelected: (v) => setState(() => _onlyLowStock = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 80),
                itemCount: items.length,
                itemBuilder: (ctx, i) {
                  final p = items[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 52,
                          height: 52,
                          color: AppColors.surfaceSoft,
                          child: p.imageUrl != null &&
                                  File(p.imageUrl!).existsSync()
                              ? Image.file(File(p.imageUrl!), fit: BoxFit.cover)
                              : const Icon(Icons.cake_outlined,
                                  color: AppColors.primary),
                        ),
                      ),
                      title: Text(p.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${AppFormatters.rupiah(p.price)} • Stok: ${p.stock} (${p.stock > 0 ? "Tersedia" : "Habis"})',
                        style: TextStyle(
                          color: p.stock > 0
                              ? AppColors.textSecondary
                              : AppColors.danger,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined,
                                color: AppColors.primary),
                            onPressed: () => _showProductForm(existing: p),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: AppColors.danger),
                            onPressed: () async {
                              final ok = await showConfirmDeleteDialog(
                                context,
                                title: 'Hapus Produk?',
                                message: 'Hapus "${p.name}" dari katalog?',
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
              ),
            ),
          ] else ...[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Kontrol Stok Cepat',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  ...provider.products.map((p) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(p.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                              'Status: ${p.stock > 0 ? "Tersedia" : "Habis"}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              StatusPillBadge(
                                text: '${p.stock} unit',
                                backgroundColor: p.stock > 0
                                    ? AppColors.successLight
                                    : AppColors.dangerLight,
                                textColor: p.stock > 0
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(76, 36),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10)),
                                onPressed: () => _showAdjustStockDialog(p),
                                child: const Text('Ubah',
                                    style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        ),
                      )),
                  const SizedBox(height: 16),
                  const Text('Riwayat Perubahan Stok',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (provider.stockMovements.isEmpty)
                    const EmptyStateView(
                      icon: Icons.swap_vert_rounded,
                      title: 'Belum ada riwayat mutasi stok',
                      subtitle:
                          'Perubahan stok dari penjualan atau restock tercatat otomatis.',
                    )
                  else
                    ...provider.stockMovements.map((m) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(
                                '${m.productName} (${m.quantityChange >= 0 ? "+${m.quantityChange}" : m.quantityChange})'),
                            subtitle: Text(
                                '${m.note} • ${m.stockBefore} → ${m.stockAfter} oleh ${m.userName}'),
                            trailing: Text(AppFormatters.timeWib(m.createdAt),
                                style: const TextStyle(fontSize: 11)),
                          ),
                        )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
