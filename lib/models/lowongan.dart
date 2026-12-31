import '../utils/helpers.dart';

class Lowongan {
  final int id;
  final String posisi;
  final String perusahaan;
  final String lokasiKerja;
  final String? deskripsi;
  final int? gaji;
  final DateTime? createdAt;

  const Lowongan({
    required this.id,
    required this.posisi,
    required this.perusahaan,
    required this.lokasiKerja,
    this.deskripsi,
    this.gaji,
    this.createdAt,
  });

  factory Lowongan.fromJson(Map<String, dynamic> json) {
    return Lowongan(
      id: parseInt(json['id']) ?? 0,
      posisi: json['posisi']?.toString() ?? '',
      perusahaan: json['perusahaan']?.toString() ?? '',
      lokasiKerja: json['lokasi_kerja']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
      gaji: parseInt(json['gaji']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')
          ?.toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'posisi': posisi,
      'perusahaan': perusahaan,
      'lokasi_kerja': lokasiKerja,
      'deskripsi': deskripsi,
      'gaji': gaji,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  String get searchText => '$posisi $perusahaan $lokasiKerja'.toLowerCase();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'posisi': posisi,
      'perusahaan': perusahaan,
      'lokasi_kerja': lokasiKerja,
      'deskripsi': deskripsi,
      'gaji': gaji,
      'created_at': createdAt?.toIso8601String(),
      'synced_at': DateTime.now().toIso8601String(),
    };
  }

  factory Lowongan.fromMap(Map<String, dynamic> map) {
    return Lowongan(
      id: parseInt(map['id']) ?? 0,
      posisi: map['posisi']?.toString() ?? '',
      perusahaan: map['perusahaan']?.toString() ?? '',
      lokasiKerja: map['lokasi_kerja']?.toString() ?? '',
      deskripsi: map['deskripsi']?.toString(),
      gaji: parseInt(map['gaji']),
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? ''),
    );
  }
}
