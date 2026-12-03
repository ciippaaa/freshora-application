import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/app_snackbar.dart';
import '../../widgets/confirm_dialog.dart';
import '../product/product_detail_screen.dart';
import '../product/product_form_screen.dart';
import 'widgets/manage_product_tile.dart';

/// Halaman khusus ADMIN: kelola (tambah/edit/hapus) produk.
class ManageScreen extends StatelessWidget {
  const ManageScreen({super.key});

  Future<void> _delete(BuildContext context, Product p) async {
    final ok = await confirmDialog(context,
        title: 'Hapus produk?',
        message: 'Produk "${p.name}" akan dihapus permanen.');
    if (!ok || !context.mounted) return;
    try {
      await context.read<ProductProvider>().remove(p.id);
      if (context.mounted) showSnack(context, 'Produk berhasil dihapus');
    } on ApiException catch (e) {
      if (context.mounted) showSnack(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppColors.bg,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Tambah'),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const ProductFormScreen())),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Kelola Produk',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('${pp.products.length} produk tersimpan',
                  style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 16),
              Expanded(
                child: pp.products.isEmpty
                    ? const Center(child: Text('Belum ada produk.'))
                    : RefreshIndicator(
                        onRefresh: () => context.read<ProductProvider>().load(),
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 170),
                          itemCount: pp.products.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (_, i) {
                            final p = pp.products[i];
                            return ManageProductTile(
                              product: p,
                              index: i,
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          ProductDetailScreen(product: p))),
                              onEdit: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          ProductFormScreen(product: p))),
                              onDelete: () => _delete(context, p),
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
