
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

import '../core/config/app_config.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/api_exception.dart';

class AuthProvider extends ChangeNotifier {
  final _api = ApiClient.instance;

  AppUser? user;
  bool loading = false;
  bool uploadingPhoto = false;
  bool updatingProfile = false;

  bool get isLoggedIn => user != null && _api.token != null;
  bool get isAdmin => user?.isAdmin ?? false;

  Future<void> init() async {
    _api.onUnauthorized = () => logout();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final userJson = prefs.getString('user');

    if (token != null && userJson != null) {
      try {
        _api.token = token;
        user = AppUser.fromJson(
          jsonDecode(userJson) as Map<String, dynamic>,
        );

        // Jangan batalkan sesi jika refresh profil gagal.
        await refreshProfile();
      } catch (e) {
        debugPrint('Init auth error: $e');
      }
    }

    notifyListeners();
  }

  String? _findString(dynamic node, List<String> keys) {
    if (node is Map) {
      for (final key in keys) {
        final value = node[key];
        if (value is String && value.isNotEmpty) {
          return value;
        }
      }

      for (final value in node.values) {
        final result = _findString(value, keys);
        if (result != null) return result;
      }
    }

    return null;
  }

  Map<String, dynamic>? _findUser(dynamic res) {
    if (res is Map) {
      final data = res['data'];

      if (data is Map) {
        if (data['user'] is Map) {
          return Map<String, dynamic>.from(data['user']);
        }
        return Map<String, dynamic>.from(data);
      }

      final u = res['user'];
      if (u is Map) {
        return Map<String, dynamic>.from(u);
      }
    }

    return null;
  }

  Map<String, dynamic> _jwtPayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return {};

      final decoded = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );

      final result = jsonDecode(decoded);

      return result is Map
          ? Map<String, dynamic>.from(result)
          : {};
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveUser() async {
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user!.toJson()));
  }

  Future<void> refreshProfile() async {
    if (user == null) return;

    try {
      final res = await _api.get('/auth/profile');
      final data = _findUser(res);

      if (data == null) return;

      user = AppUser.fromJson({
        ...user!.toJson(),
        ...data,
      });

      await _saveUser();
      notifyListeners();
    } catch (e) {
      debugPrint('Refresh profile error: $e');
    }
  }

  Future<void> login(String email, String password) async {
    loading = true;
    notifyListeners();

    try {
      final res = await _api.post(
        AppConfig.loginPath,
        {
          'email': email,
          'password': password,
        },
      );

      final token = _findString(
        res,
        ['token', 'accessToken', 'access_token', 'jwt', 'authToken'],
      );

      if (token == null) {
        throw ApiException('Response login tidak berisi token.');
      }

      final data = _findUser(res);
      final payload = _jwtPayload(token);
      final userData = data ?? payload;

      _api.token = token;

      user = AppUser.fromJson({
        ...userData,
        'id': userData['id'] ?? payload['id'],
        'name': userData['name'] ??
            payload['name'] ??
            email.split('@').first,
        'email': userData['email'] ?? payload['email'] ?? email,
        'role': userData['role'] ?? payload['role'] ?? 'user',
        'image': userData['image'] ?? payload['image'],
        'phone': userData['phone'] ?? payload['phone'],
        'address': userData['address'] ?? payload['address'],
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await _saveUser();

      notifyListeners();

      // Refresh hanya untuk memperbarui data profil.
      await refreshProfile();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    loading = true;
    notifyListeners();

    try {
      await _api.post(
        AppConfig.registerPath,
        {
          'name': name,
          'email': email,
          'password': password,
        },
      );
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (user == null) {
      throw ApiException('Silakan login terlebih dahulu.');
    }

    updatingProfile = true;
    notifyListeners();

    try {
      await _api.put(
        '/auth/profile',
        {
          'name': name,
          'phone': phone,
          'address': address,
        },
      );

      user = AppUser(
        id: user!.id,
        name: name,
        email: user!.email,
        role: user!.role,
        profilePicture: user!.profilePicture,
        phone: phone,
        address: address,
      );

      await _saveUser();
    } finally {
      updatingProfile = false;
      notifyListeners();
    }
  }

  Future<void> uploadProfilePicture(XFile file) async {
    if (user == null) {
      throw ApiException('Silakan login terlebih dahulu.');
    }

    uploadingPhoto = true;
    notifyListeners();

    try {
      final res = await _api.multipart(
        'PUT',
        '/auth/profile',
        {},
        file: file,
        fileField: 'image',
      );

      final imageUrl = _findString(
        res,
        ['image', 'profile_picture', 'profilePicture', 'photo', 'foto'],
      );

      if (imageUrl == null) {
        throw ApiException(
          'URL foto tidak ditemukan. Periksa response backend.',
        );
      }

      user = AppUser(
        id: user!.id,
        name: user!.name,
        email: user!.email,
        role: user!.role,
        profilePicture: imageUrl,
        phone: user!.phone,
        address: user!.address,
      );

      await _saveUser();
    } finally {
      uploadingPhoto = false;
      notifyListeners();
    }
  }

  Future<void> updateProfilePhoto(XFile file) async {
    await uploadProfilePicture(file);
  }

  Future<void> logout() async {
    _api.token = null;
    user = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('user');

    notifyListeners();
  }
}
