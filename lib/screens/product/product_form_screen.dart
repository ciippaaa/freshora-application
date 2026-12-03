import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../services/api_exception.dart';
import '../../widgets/app_snackbar.dart';
import 'widgets/image_picker_box.dart';

/// Form tambah (product == null) / edit produk. Hanya bisa dibuka admin.
class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});
  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _desc = TextEditingController(text: widget.product?.description);
  late final _price = TextEditingController(
      text: widget.product == null
          ? ''
          : widget.product!.price.round().toString());
  late final _stock =
      TextEditingController(text: widget.product?.stock.toString() ?? '');
  int? _categoryId;
  XFile? _image;
  Uint8List? _preview;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.product?.categoryId;
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 1600);
    if (picked == null) return;

    // Validasi tipe & ukuran file di sisi aplikasi
    final ext = picked.name.split('.').last.toLowerCase();
    if (!AppConfig.allowedExt.contains(ext)) {
      if (mounted) {
        showSnack(context, 'Tipe file harus JPG, PNG, atau WEBP', error: true);
      }
      return;
    }
    final bytes = await picked.readAsBytes();
    if (bytes.length > AppConfig.maxImageBytes) {
      if (mounted) {
        showSnack(context, 'Ukuran gambar maksimal 2 MB', error: true);
      }
      return;
    }
    setState(() {
      _image = picked;
      _preview = bytes;
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    try {
      await context.read<ProductProvider>().save(
        id: widget.product?.id,
        fields: {
          'name': _name.text.trim(),
          'description': _desc.text.trim(),
          'price': _price.text.trim(),
          'stock': _stock.text.trim(),
          if (_categoryId != null) 'category_id': '$_categoryId',
        },
        image: _image,
      );
      nav.pop();
      if (nav.context.mounted) {
        showSnack(nav.context,
            _isEdit ? 'Produk berhasil diperbarui' : 'Produk berhasil ditambahkan');
      }
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<ProductProvider>().categories;
    final existing = widget.product?.imageUrl;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(_isEdit ? 'Edit Produk' : 'Tambah Produk',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              children: [
                ImagePickerBox(
                    preview: _preview, existingUrl: existing, onTap: _pickImage),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nama produk'),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.isEmpty) return 'Nama produk wajib diisi';
                    if (s.length < 3) return 'Minimal 3 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  value: categories.any((c) => c.id == _categoryId)
                      ? _categoryId
                      : null,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: categories
                      .map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _categoryId = v),
                  validator: (v) => v == null ? 'Pilih kategori' : null,
                ),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Harga', prefixText: 'Rp '),
                      validator: (v) {
                        final n = double.tryParse(v?.trim() ?? '');
                        if (n == null) return 'Harga wajib berupa angka';
                        if (n <= 0) return 'Harga harus > 0';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _stock,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stok'),
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        if (n == null) return 'Stok wajib angka bulat';
                        if (n < 0) return 'Stok tidak boleh negatif';
                        return null;
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _desc,
                  maxLines: 4,
                  decoration: const InputDecoration(
                      labelText: 'Deskripsi', alignLabelWithHint: true),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Produk'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
