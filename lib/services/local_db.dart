import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/lamaran.dart';
import '../models/lowongan.dart';
import '../models/user.dart';

class LocalDb {
  LocalDb._();
  static final LocalDb instance = LocalDb._();

  Database? _db;
  SharedPreferences? _prefs;

  static const _webSessionKey = 'jf_session';
  static const _webSettingPrefix = 'jf_setting_';
  static const _webLowonganKey = 'jf_lowongan';
  static const _webLamaranKey = 'jf_lamaran';

  Future<SharedPreferences> get _webPrefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = join(await getDatabasesPath(), 'jobfinder.db');

    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE session (
            id INTEGER PRIMARY KEY,
            token TEXT NOT NULL,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            role TEXT NOT NULL,
            login_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE lowongan (
            id INTEGER PRIMARY KEY,
            posisi TEXT NOT NULL,
            perusahaan TEXT NOT NULL,
            lokasi_kerja TEXT NOT NULL,
            deskripsi TEXT,
            gaji INTEGER,
            created_at TEXT,
            synced_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE lamaran (
            id INTEGER PRIMARY KEY,
            user_id INTEGER NOT NULL,
            lowongan_id INTEGER NOT NULL,
            deskripsi_lamaran TEXT NOT NULL,
            nama_cv TEXT,
            cv_url TEXT,
            lowongan_posisi TEXT,
            lowongan_perusahaan TEXT,
            user_name TEXT,
            created_at TEXT,
            synced_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> saveSession(String token, User user) async {
    final row = {
      'id': 1,
      'token': token,
      ...user.toMap(),
      'login_at': DateTime.now().toIso8601String(),
    };

    if (kIsWeb) {
      final prefs = await _webPrefs;
      await prefs.setString(_webSessionKey, jsonEncode(row));
      return;
    }

    final db = await database;
    await db.insert(
      'session',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getToken() async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final raw = prefs.getString(_webSessionKey);
      if (raw == null) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map['token'] as String?;
    }

    final db = await database;
    final rows = await db.query('session', where: 'id = 1');
    return rows.isEmpty ? null : rows.first['token'] as String?;
  }

  Future<User?> getSessionUser() async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final raw = prefs.getString(_webSessionKey);
      if (raw == null) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return User.fromMap(map);
    }

    final db = await database;
    final rows = await db.query('session', where: 'id = 1');
    return rows.isEmpty ? null : User.fromMap(rows.first);
  }

  Future<void> updateSessionUser(User user) async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final raw = prefs.getString(_webSessionKey);
      if (raw == null) return;
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      map.addAll(user.toMap());
      await prefs.setString(_webSessionKey, jsonEncode(map));
      return;
    }

    final db = await database;
    await db.update('session', user.toMap(), where: 'id = 1');
  }

  Future<void> clearSession() async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      await prefs.remove(_webSessionKey);
      return;
    }

    final db = await database;
    await db.delete('session');
  }

  Future<String?> getSetting(String key) async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      return prefs.getString('$_webSettingPrefix$key');
    }

    final db = await database;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> saveSetting(String key, String value) async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      await prefs.setString('$_webSettingPrefix$key', value);
      return;
    }

    final db = await database;
    await db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<DateTime?> getLastSync() async {
    final value = await getSetting('last_sync');
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<void> saveLastSync(DateTime time) =>
      saveSetting('last_sync', time.toIso8601String());

  Future<void> replaceLowongan(List<Lowongan> items) async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final list = items.map((e) => e.toMap()).toList();
      await prefs.setString(_webLowonganKey, jsonEncode(list));
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('lowongan');
      final batch = txn.batch();
      for (final item in items) {
        batch.insert('lowongan', item.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> saveLowongan(Lowongan item) async {
    if (kIsWeb) {
      final current = await getLowonganList();
      final idx = current.indexWhere((e) => e.id == item.id);
      if (idx >= 0) {
        current[idx] = item;
      } else {
        current.insert(0, item);
      }
      await replaceLowongan(current);
      return;
    }

    final db = await database;
    await db.insert(
      'lowongan',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Lowongan>> getLowonganList() async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final raw = prefs.getString(_webLowonganKey);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Lowongan.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final db = await database;
    final rows = await db.query('lowongan', orderBy: 'id DESC');
    return rows.map(Lowongan.fromMap).toList();
  }

  Future<Lowongan?> getLowongan(int id) async {
    if (kIsWeb) {
      final list = await getLowonganList();
      for (final item in list) {
        if (item.id == id) return item;
      }
      return null;
    }

    final db = await database;
    final rows = await db.query('lowongan', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Lowongan.fromMap(rows.first);
  }

  Future<void> deleteLowongan(int id) async {
    if (kIsWeb) {
      final list = await getLowonganList();
      list.removeWhere((e) => e.id == id);
      await replaceLowongan(list);
      return;
    }

    final db = await database;
    await db.delete('lowongan', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> replaceLamaran(List<Lamaran> items) async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final list = items.map((e) => e.toMap()).toList();
      await prefs.setString(_webLamaranKey, jsonEncode(list));
      return;
    }

    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('lamaran');
      final batch = txn.batch();
      for (final item in items) {
        batch.insert('lamaran', item.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<void> saveLamaran(Lamaran item) async {
    if (kIsWeb) {
      final current = await getLamaranList();
      final idx = current.indexWhere((e) => e.id == item.id);
      if (idx >= 0) {
        current[idx] = item;
      } else {
        current.insert(0, item);
      }
      await replaceLamaran(current);
      return;
    }

    final db = await database;
    await db.insert(
      'lamaran',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Lamaran>> getLamaranList() async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      final raw = prefs.getString(_webLamaranKey);
      if (raw == null) return [];
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Lamaran.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final db = await database;
    final rows = await db.query('lamaran', orderBy: 'id DESC');
    return rows.map(Lamaran.fromMap).toList();
  }

  Future<void> deleteLamaran(int id) async {
    if (kIsWeb) {
      final list = await getLamaranList();
      list.removeWhere((e) => e.id == id);
      await replaceLamaran(list);
      return;
    }

    final db = await database;
    await db.delete('lamaran', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearLamaran() async {
    if (kIsWeb) {
      final prefs = await _webPrefs;
      await prefs.remove(_webLamaranKey);
      return;
    }

    final db = await database;
    await db.delete('lamaran');
  }
}
