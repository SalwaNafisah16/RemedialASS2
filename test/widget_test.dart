import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jobfinder_mobile_707012400112/models/lamaran.dart';
import 'package:jobfinder_mobile_707012400112/models/lowongan.dart';
import 'package:jobfinder_mobile_707012400112/models/upload_file.dart';
import 'package:jobfinder_mobile_707012400112/models/user.dart';
import 'package:jobfinder_mobile_707012400112/utils/helpers.dart';

void main() {
  group('Model serialization (JSON & SQLite Map)', () {
    test('User fromJson, toJson, toMap, fromMap', () {
      final user = User.fromJson({
        'id': 1,
        'name': 'Administrator',
        'email': 'admin@jobfinder.test',
        'role': 'admin',
      });

      expect(user.id, 1);
      expect(user.isAdmin, isTrue);
      expect(user.toJson()['role'], 'admin');

      final restored = User.fromMap(user.toMap());
      expect(restored.id, user.id);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.role, user.role);
    });

    test('Lowongan fromJson, toMap, fromMap', () {
      final lowongan = Lowongan.fromJson({
        'id': 5,
        'posisi': 'Barista',
        'perusahaan': 'Kopi Pangalengan',
        'lokasi_kerja': 'Pangalengan',
        'deskripsi': 'Meracik kopi.',
        'gaji': 3800000,
        'created_at': '2026-12-06T10:37:00.000000Z',
      });

      expect(lowongan.id, 5);
      expect(lowongan.gaji, 3800000);
      expect(lowongan.searchText, contains('pangalengan'));

      final restored = Lowongan.fromMap(lowongan.toMap());
      expect(restored.posisi, 'Barista');
      expect(restored.perusahaan, 'Kopi Pangalengan');
      expect(restored.gaji, 3800000);
    });

    test('Lamaran fromJson, toMap, fromMap with relations', () {
      final lamaran = Lamaran.fromJson({
        'id': 10,
        'user_id': 2,
        'lowongan_id': 5,
        'deskripsi_lamaran': 'Berpengalaman 2 tahun.',
        'nama_cv': 'cv_andi.pdf',
        'cv_url': 'http://10.21.36.25:8000/storage/cv/cv_andi.pdf',
        'lowongan': {
          'id': 5,
          'posisi': 'Web Developer',
          'perusahaan': 'CV Kreatif Digital',
        },
        'user': {'id': 2, 'name': 'Andi Pratama'},
        'created_at': '2026-12-06T10:36:00.000000Z',
      });

      expect(lamaran.hasCv, isTrue);
      expect(lamaran.lowongan?.posisi, 'Web Developer');
      expect(lamaran.user?.name, 'Andi Pratama');

      final restored = Lamaran.fromMap(lamaran.toMap());
      expect(restored.id, 10);
      expect(restored.lowongan?.posisi, 'Web Developer');
      expect(restored.lowongan?.perusahaan, 'CV Kreatif Digital');
      expect(restored.user?.name, 'Andi Pratama');
    });
  });

  group('Helpers & UploadFile', () {
    test('formatRupiah formats Indonesian currency cleanly', () {
      expect(formatRupiah(3800000), 'Rp 3.800.000');
      expect(formatRupiah(0), 'Rp 0');
      expect(formatRupiah(null), '-');
    });

    test('isAllowedCv only accepts pdf, doc, docx', () {
      expect(isAllowedCv('CV_Andi.pdf'), isTrue);
      expect(isAllowedCv('resume.DOCX'), isTrue);
      expect(isAllowedCv('lamaran.doc'), isTrue);
      expect(isAllowedCv('foto.jpg'), isFalse);
      expect(isAllowedCv('arsip.zip'), isFalse);
    });

    test('UploadFile.sizeText formats KB and MB', () {
      final small = UploadFile(name: 'a.pdf', bytes: Uint8List(512 * 1024));
      final large = UploadFile(
        name: 'b.pdf',
        bytes: Uint8List(2 * 1024 * 1024),
      );
      expect(small.sizeText, '512 KB');
      expect(large.sizeText, '2.0 MB');
    });
  });
}
