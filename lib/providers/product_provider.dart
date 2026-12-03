import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/config/app_config.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../services/api_client.dart';
import '../services/api_exception.dart';

class ProductProvider extends ChangeNotifier {
  final _api = ApiClient.instance;

  List<Product> products = [];
  List<Category> categories = [];
  bool loading = false;
  String? error;

  int? selectedCategory; // null = semua
  String query = '';
  Set<int> favorites = {};

  ProductProvider() {
    _loadFavorites();
  }

  List<Product> get filtered => products.where((p) {
        final okCat = selectedCategory == null || p.categoryId == selectedCategory;
        final okQ = query.isEmpty ||
            p.name.toLowerCase().contains(query.toLowerCase());
        return okCat && okQ;
      }).toList();

  List<Product> get favoriteProducts =>
      products.where((p) => favorites.contains(p.id)).toList();

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res = await _api.get(AppConfig.productsPath);
      products = ApiClient.extractList(res).map(Product.fromJson).toList();
      // kategori opsional: kalau gagal, produk tetap tampil
      try {
        final c = await _api.get(AppConfig.categoriesPath);
        categories = ApiClient.extractList(c).map(Category.fromJson).toList();
      } catch (_) {}
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<Product> fetchDetail(int id) async {
    final res = await _api.get('${AppConfig.productsPath}/$id');
    return Product.fromJson(ApiClient.extractMap(res));
  }

  void setCategory(int? id) {
    selectedCategory = id;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  Future<void> save({
    int? id, // null = tambah baru
    required Map<String, String> fields,
    XFile? image,
  }) async {
    await _api.multipart(
      id == null ? 'POST' : 'PUT',
      id == null ? AppConfig.productsPath : '${AppConfig.productsPath}/$id',
      fields,
      file: image,
    );
    await load();
  }

  Future<void> remove(int id) async {
    await _api.delete('${AppConfig.productsPath}/$id');
    favorites.remove(id);
    _saveFavorites();
    await load();
  }

  // ---- Favorit (disimpan lokal di perangkat) ----
  Future<void> _loadFavorites() async {
    final p = await SharedPreferences.getInstance();
    favorites = (p.getStringList('favorites') ?? []).map(int.parse).toSet();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('favorites', favorites.map((e) => '$e').toList());
  }

  void toggleFavorite(int id) {
    favorites.contains(id) ? favorites.remove(id) : favorites.add(id);
    _saveFavorites();
    notifyListeners();
  }
}
