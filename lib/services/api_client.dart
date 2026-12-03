
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../core/config/app_config.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  String? token;
  void Function()? onUnauthorized;

  static const _timeout = Duration(seconds: 20);

  Uri _uri(String path) {
    return Uri.parse('${AppConfig.apiBase}$path');
  }

  Map<String, String> _headers({bool json = true}) {
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // GET
  Future<dynamic> get(String path) {
    return _run(
      () => http.get(
        _uri(path),
        headers: _headers(),
      ),
    );
  }

  // POST
  Future<dynamic> post(
    String path,
    Map<String, dynamic> body,
  ) {
    return _run(
      () => http.post(
        _uri(path),
        headers: _headers(),
        body: jsonEncode(body),
      ),
    );
  }

  // PUT
  Future<dynamic> put(
    String path,
    Map<String, dynamic> body,
  ) {
    return _run(
      () => http.put(
        _uri(path),
        headers: _headers(),
        body: jsonEncode(body),
      ),
    );
  }

  // PATCH
  Future<dynamic> patch(
    String path,
    Map<String, dynamic> body,
  ) {
    return _run(
      () => http.patch(
        _uri(path),
        headers: _headers(),
        body: jsonEncode(body),
      ),
    );
  }

  // DELETE
  Future<dynamic> delete(String path) {
    return _run(
      () => http.delete(
        _uri(path),
        headers: _headers(),
      ),
    );
  }

  // MULTIPART / UPLOAD
  Future<dynamic> multipart(
    String method,
    String path,
    Map<String, String> fields, {
    XFile? file,
    String fileField = 'image',
  }) {
    return _run(() async {
      final req = http.MultipartRequest(
        method,
        _uri(path),
      );

      req.headers.addAll(_headers(json: false));
      req.fields.addAll(fields);

      if (file != null) {
        final ext = file.name.split('.').last.toLowerCase();

        final sub = ext == 'png'
            ? 'png'
            : ext == 'webp'
                ? 'webp'
                : 'jpeg';

        req.files.add(
          http.MultipartFile.fromBytes(
            fileField,
            await file.readAsBytes(),
            filename: file.name,
            contentType: MediaType('image', sub),
          ),
        );
      }

      final streamed = await req.send();
      return http.Response.fromStream(streamed);
    });
  }

  // REQUEST HANDLER
  Future<dynamic> _run(
    Future<http.Response> Function() call,
  ) async {
    try {
      final res = await call().timeout(_timeout);
      return _handle(res);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Koneksi timeout. Coba lagi.');
    } catch (e) {
      throw ApiException(
        'Tidak dapat terhubung ke server. '
        'Pastikan backend menyala (${AppConfig.host}).',
      );
    }
  }

  // RESPONSE HANDLER
  dynamic _handle(http.Response res) {
    dynamic body;

    if (res.body.isNotEmpty) {
      try {
        body = jsonDecode(res.body);
      } catch (_) {
        body = res.body;
      }
    }

    final code = res.statusCode;

    if (code >= 200 && code < 300) {
      return body;
    }

    if (code == 401 && token != null) {
      onUnauthorized?.call();
    }

    throw ApiException(
      _messageFrom(body, code),
      statusCode: code,
    );
  }

  // ERROR MESSAGE
  String _messageFrom(dynamic body, int code) {
    if (body is Map) {
      final errs = body['errors'];

      if (errs is List && errs.isNotEmpty) {
        return errs
            .map(
              (e) => e is Map
                  ? (e['msg'] ?? e['message'] ?? '')
                  : e,
            )
            .where((e) => e.toString().isNotEmpty)
            .join('\n');
      }

      if (errs is Map && errs.isNotEmpty) {
        return errs.values
            .map((e) => e.toString())
            .join('\n');
      }

      final message = body['message'] ?? body['error'];

      if (message != null) {
        return message.toString();
      }
    }

    switch (code) {
      case 400:
      case 422:
        return 'Data yang dikirim tidak valid.';
      case 401:
        return 'Email/password salah atau sesi berakhir.';
      case 403:
        return 'Kamu tidak punya akses untuk aksi ini.';
      case 404:
        return 'Endpoint tidak ditemukan.';
      case 409:
        return 'Data sudah ada.';
      case 413:
        return 'Ukuran file terlalu besar.';
      default:
        return 'Terjadi kesalahan server ($code).';
    }
  }

  // EXTRACT LIST
  static List<Map<String, dynamic>> extractList(dynamic body) {
    dynamic list = body;

    if (body is Map) {
      list = body['data'] ??
          body['products'] ??
          body['categories'] ??
          body['items'];

      if (list is Map) {
        list = list['rows'] ??
            list['items'] ??
            list['products'];
      }
    }

    if (list is! List) return [];

    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // EXTRACT MAP
  static Map<String, dynamic> extractMap(dynamic body) {
    if (body is Map) {
      final data = body['data'];

      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }

      return Map<String, dynamic>.from(body);
    }

    return {};
  }
}
