import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/lamaran.dart';
import '../models/lowongan.dart';
import '../models/upload_file.dart';
import '../models/user.dart';
import 'local_db.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final Map<String, List<String>> errors;

  const ApiException(this.message, this.statusCode, {this.errors = const {}});

  bool get isNetwork => statusCode == 0;

  @override
  String toString() => message;
}

class ApiService {
  final http.Client client;
  final LocalDb db;
  final String baseUrl;
  final Duration timeout;

  void Function()? onUnauthorized;

  ApiService({
    http.Client? client,
    LocalDb? db,
    String? baseUrl,
    Duration? timeout,
  }) : client = client ?? http.Client(),
       db = db ?? LocalDb.instance,
       baseUrl = baseUrl ?? ApiConfig.baseUrl,
       timeout = timeout ?? ApiConfig.timeout;

  Future<String?> getToken() => db.getToken();

  Future<void> clearLocalAuth() async {
    await db.clearSession();
    await db.clearLamaran();
  }

  Uri _url(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('$baseUrl$path');
    return query == null || query.isEmpty
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<Map<String, String>> _headers({
    bool withToken = false,
    bool isJson = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      if (isJson) 'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<dynamic> _send(
    Future<http.Response> Function() request, {
    bool withToken = false,
    bool triggerUnauthorized = true,
  }) async {
    http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw ApiException(
        'Gagal terhubung ke server (timeout ${timeout.inSeconds} detik).\n'
        'Pastikan server Laravel berjalan di $baseUrl',
        0,
      );
    } catch (_) {
      throw ApiException(
        'Gagal terhubung ke server.\n'
        'Pastikan jaringan aktif dan server berjalan di $baseUrl',
        0,
      );
    }

    dynamic data;
    try {
      final rawBody = utf8.decode(response.bodyBytes);
      data = rawBody.isEmpty ? null : jsonDecode(rawBody);
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    if (response.statusCode == 401 && withToken && triggerUnauthorized) {
      onUnauthorized?.call();
    }

    final fieldErrors = <String, List<String>>{};
    if (data is Map && data['errors'] is Map) {
      final rawErrors = data['errors'] as Map;
      rawErrors.forEach((key, value) {
        fieldErrors[key.toString()] = value is List
            ? value.map((e) => e.toString()).toList()
            : [value.toString()];
      });
    }

    String message;
    if (response.statusCode == 422 && fieldErrors.isNotEmpty) {
      message = fieldErrors.values.map((e) => e.first).join('\n');
    } else if (data is Map &&
        data['message'] != null &&
        data['message'].toString().isNotEmpty) {
      final serverMsg = data['message'].toString();
      message = serverMsg == 'Unauthenticated.'
          ? 'Sesi login habis, silakan login ulang.'
          : serverMsg;
    } else {
      message = switch (response.statusCode) {
        401 =>
          withToken
              ? 'Sesi login habis, silakan login ulang.'
              : 'Email atau password salah.',
        403 => 'Anda tidak memiliki izin untuk melakukan aksi ini.',
        404 => 'Data tidak ditemukan.',
        409 => 'Email sudah terdaftar.',
        422 => 'Data gagal validasi, periksa kembali isian form.',
        >= 500 => 'Terjadi kesalahan pada server.',
        _ => 'Terjadi kesalahan (kode ${response.statusCode}).',
      };
    }

    throw ApiException(message, response.statusCode, errors: fieldErrors);
  }

  Map<String, dynamic> _extractMap(dynamic data) {
    if (data is Map && data['data'] is Map) {
      return Map<String, dynamic>.from(data['data'] as Map);
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return {};
  }

  List<Map<String, dynamic>> _extractList(dynamic data) {
    final raw = (data is Map && data['data'] is List)
        ? data['data'] as List
        : (data is List ? data : const []);
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    await _send(
      () async => client.post(
        _url('/register'),
        headers: await _headers(),
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        }),
      ),
    );
  }

  Future<User> login(String email, String password) async {
    final data = await _send(
      () async => client.post(
        _url('/login'),
        headers: await _headers(),
        body: jsonEncode({'email': email, 'password': password}),
      ),
    );

    final map = Map<String, dynamic>.from(data as Map);
    final token = (map['token'] ?? map['access_token'])?.toString() ?? '';
    final userMap = Map<String, dynamic>.from(map['user'] as Map);
    final user = User.fromJson(userMap);

    await db.saveSession(token, user);
    return user;
  }

  Future<User> getMe() async {
    final data = await _send(
      () async =>
          client.get(_url('/me'), headers: await _headers(withToken: true)),
      withToken: true,
      triggerUnauthorized: false,
    );
    return User.fromJson(_extractMap(data));
  }

  Future<void> logout() async {
    try {
      await _send(
        () async => client.post(
          _url('/logout'),
          headers: await _headers(withToken: true),
        ),
        withToken: true,
        triggerUnauthorized: false,
      );
    } finally {
      await clearLocalAuth();
    }
  }

  Future<List<Lowongan>> getLowonganList({String? search}) async {
    final query = (search != null && search.trim().isNotEmpty)
        ? {'search': search.trim()}
        : null;
    final data = await _send(
      () async =>
          client.get(_url('/lowongan', query), headers: await _headers()),
    );
    return _extractList(data).map(Lowongan.fromJson).toList();
  }

  Future<Lowongan> getLowonganDetail(int id) async {
    final data = await _send(
      () async => client.get(_url('/lowongan/$id'), headers: await _headers()),
    );
    return Lowongan.fromJson(_extractMap(data));
  }

  Future<Lowongan> createLowongan({
    required String posisi,
    required String perusahaan,
    required String lokasiKerja,
    String? deskripsi,
    int? gaji,
  }) async {
    final payload = <String, dynamic>{
      'posisi': posisi,
      'perusahaan': perusahaan,
      'lokasi_kerja': lokasiKerja,
      if (deskripsi != null && deskripsi.trim().isNotEmpty)
        'deskripsi': deskripsi.trim(),
      'gaji': ?gaji,
    };

    final data = await _send(
      () async => client.post(
        _url('/lowongan'),
        headers: await _headers(withToken: true),
        body: jsonEncode(payload),
      ),
      withToken: true,
    );
    return Lowongan.fromJson(_extractMap(data));
  }

  Future<Lowongan> updateLowongan(
    int id, {
    required String posisi,
    required String perusahaan,
    required String lokasiKerja,
    String? deskripsi,
    int? gaji,
  }) async {
    final payload = <String, dynamic>{
      'posisi': posisi,
      'perusahaan': perusahaan,
      'lokasi_kerja': lokasiKerja,
      'deskripsi': (deskripsi != null && deskripsi.trim().isNotEmpty)
          ? deskripsi.trim()
          : null,
      'gaji': gaji,
    };

    final data = await _send(
      () async => client.patch(
        _url('/lowongan/$id'),
        headers: await _headers(withToken: true),
        body: jsonEncode(payload),
      ),
      withToken: true,
    );
    return Lowongan.fromJson(_extractMap(data));
  }

  Future<void> deleteLowongan(int id) async {
    await _send(
      () async => client.delete(
        _url('/lowongan/$id'),
        headers: await _headers(withToken: true),
      ),
      withToken: true,
    );
  }

  Future<List<Lamaran>> getLamaranList() async {
    final data = await _send(
      () async => client.get(
        _url('/lamaran'),
        headers: await _headers(withToken: true),
      ),
      withToken: true,
    );
    return _extractList(data).map(Lamaran.fromJson).toList();
  }

  Future<http.Response> _sendMultipart(
    String path,
    Map<String, String> fields,
    UploadFile? cv,
  ) async {
    final request = http.MultipartRequest('POST', _url(path));
    final headers = await _headers(withToken: true, isJson: false);
    request.headers.addAll(headers);
    request.fields.addAll(fields);

    if (cv != null) {
      request.files.add(
        http.MultipartFile.fromBytes('cv', cv.bytes, filename: cv.name),
      );
    }

    final streamed = await client.send(request);
    return http.Response.fromStream(streamed);
  }

  Future<Lamaran> createLamaran({
    required int lowonganId,
    required String deskripsiLamaran,
    UploadFile? cv,
  }) async {
    final data = await _send(
      () => _sendMultipart('/lamaran', {
        'lowongan_id': lowonganId.toString(),
        'deskripsi_lamaran': deskripsiLamaran,
      }, cv),
      withToken: true,
    );
    return Lamaran.fromJson(_extractMap(data));
  }

  Future<Lamaran> updateLamaran(
    int id, {
    required int lowonganId,
    required String deskripsiLamaran,
    UploadFile? cv,
  }) async {
    final data = await _send(
      () => _sendMultipart('/lamaran/$id', {
        '_method': 'PATCH',
        'lowongan_id': lowonganId.toString(),
        'deskripsi_lamaran': deskripsiLamaran,
      }, cv),
      withToken: true,
    );
    return Lamaran.fromJson(_extractMap(data));
  }

  Future<void> deleteLamaran(int id) async {
    await _send(
      () async => client.delete(
        _url('/lamaran/$id'),
        headers: await _headers(withToken: true),
      ),
      withToken: true,
    );
  }
}
