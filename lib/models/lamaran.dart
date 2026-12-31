import '../utils/helpers.dart';
import 'lowongan.dart';
import 'user.dart';

class Lamaran {
  final int id;
  final int userId;
  final int lowonganId;
  final String deskripsiLamaran;
  final String? namaCv;
  final String? cvUrl;
  final Lowongan? lowongan;
  final User? user;
  final DateTime? createdAt;

  const Lamaran({
    required this.id,
    required this.userId,
    required this.lowonganId,
    required this.deskripsiLamaran,
    this.namaCv,
    this.cvUrl,
    this.lowongan,
    this.user,
    this.createdAt,
  });

  bool get hasCv => cvUrl != null && cvUrl!.isNotEmpty;

  factory Lamaran.fromJson(Map<String, dynamic> json) {
    final lowonganJson = json['lowongan'];
    final userJson = json['user'];

    return Lamaran(
      id: parseInt(json['id']) ?? 0,
      userId: parseInt(json['user_id']) ?? 0,
      lowonganId: parseInt(json['lowongan_id']) ?? 0,
      deskripsiLamaran: json['deskripsi_lamaran']?.toString() ?? '',
      namaCv: json['nama_cv']?.toString(),
      cvUrl: json['cv_url']?.toString(),
      lowongan: lowonganJson is Map
          ? Lowongan.fromJson(Map<String, dynamic>.from(lowonganJson))
          : null,
      user: userJson is Map
          ? User.fromJson(Map<String, dynamic>.from(userJson))
          : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')
          ?.toLocal(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'lowongan_id': lowonganId,
      'deskripsi_lamaran': deskripsiLamaran,
      'nama_cv': namaCv,
      'cv_url': cvUrl,
      'lowongan': lowongan?.toJson(),
      'user': user?.toJson(),
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'lowongan_id': lowonganId,
      'deskripsi_lamaran': deskripsiLamaran,
      'nama_cv': namaCv,
      'cv_url': cvUrl,
      'lowongan_posisi': lowongan?.posisi,
      'lowongan_perusahaan': lowongan?.perusahaan,
      'user_name': user?.name,
      'created_at': createdAt?.toIso8601String(),
      'synced_at': DateTime.now().toIso8601String(),
    };
  }

  factory Lamaran.fromMap(Map<String, dynamic> map) {
    final lowonganId = parseInt(map['lowongan_id']) ?? 0;
    final userId = parseInt(map['user_id']) ?? 0;
    final posisi = map['lowongan_posisi']?.toString();
    final perusahaan = map['lowongan_perusahaan']?.toString();
    final userName = map['user_name']?.toString();

    return Lamaran(
      id: parseInt(map['id']) ?? 0,
      userId: userId,
      lowonganId: lowonganId,
      deskripsiLamaran: map['deskripsi_lamaran']?.toString() ?? '',
      namaCv: map['nama_cv']?.toString(),
      cvUrl: map['cv_url']?.toString(),
      lowongan: (posisi != null || perusahaan != null)
          ? Lowongan(
              id: lowonganId,
              posisi: posisi ?? '',
              perusahaan: perusahaan ?? '',
              lokasiKerja: '',
            )
          : null,
      user: userName != null ? User(id: userId, name: userName) : null,
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? ''),
    );
  }
}
