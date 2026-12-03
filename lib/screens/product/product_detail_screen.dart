import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/net_image.dart';
import '../../widgets/round_icon_button.dart';
import 'product_form_screen.dart';
import 'widgets/admin_action_bar.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});
  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Product _p = widget.product;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Ambil detail terbaru dari GET /api/products/:id
  Future<void> _refresh() async {
    try {
      final fresh = await context.read<ProductProvider>().fetchDetail(_p.id);
      if (mounted && fresh.id != 0) setState(() => _p = fresh);
    } catch (_) {
      // tetap tampilkan data dari list kalau detail gagal
    }
  }

  Future<void> _delete() async {
    final ok = await confirmDialog(context,
        title: 'Hapus produk?',
        message: 'Produk "${_p.name}" akan dihapus permanen.');
    if (!ok || !mounted) return;
    final nav = Navigator.of(context);
    try {
      await context.read<ProductProvider>().remove(_p.id);
      nav.pop();
      if (nav.context.mounted) {
        showSnack(nav.context, 'Produk berhasil dihapus');
      }
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;
    final fav = context.select<ProductProvider, bool>(
        (pp) => pp.favorites.contains(_p.id));

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  height: 360,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFE3F2E1), Color(0xFFF1F9EF)]),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(40)),
                  ),
                  child: SafeArea(
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            RoundIconButton(
                                icon: Icons.arrow_back_ios_new,
                                onTap: () => Navigator.pop(context)),
                            const Text('Detail Produk',
                                style: TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700)),
                            RoundIconButton(
                                icon: fav ? Icons.favorite : Icons.favorite_border,
                                onTap: () => context
                                    .read<ProductProvider>()
                                    .toggleFavorite(_p.id)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Hero(
                              tag: 'product-${_p.id}',
                              child: NetImage(_p.imageUrl)),
                        ),
                      ),
                    ]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(_p.name,
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w800)),
                          ),
                          if (_p.categoryName != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(_p.categoryName!,
                                  style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Text(rupiah(_p.price),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(width: 12),
                        Icon(
                            _p.stock > 0
                                ? Icons.check_circle
                                : Icons.cancel,
                            size: 18,
                            color: _p.stock > 0 ? Colors.green : Colors.red),
                        const SizedBox(width: 4),
                        Text(
                            _p.stock > 0 ? 'Stok ${_p.stock}' : 'Stok habis',
                            style: TextStyle(
                                color: _p.stock > 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600)),
                      ]),
                      const Divider(height: 32),
                      const Text('Deskripsi',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text(
                          _p.description.isEmpty
                              ? 'Belum ada deskripsi.'
                              : _p.description,
                          style: const TextStyle(
                              color: AppColors.muted, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Aksi di bawah: hanya tampil untuk admin
          if (isAdmin)
            AdminActionBar(
              onDelete: _delete,
              onEdit: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ProductFormScreen(product: _p)));
                _refresh();
              },
            ),
        ],
      ),
    );
  }
}
