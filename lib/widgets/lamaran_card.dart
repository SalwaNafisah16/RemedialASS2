import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/lamaran.dart';
import '../utils/helpers.dart';

class LamaranCard extends StatelessWidget {
  final Lamaran lamaran;
  final bool isAdmin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const LamaranCard({
    super.key,
    required this.lamaran,
    required this.isAdmin,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final posisi =
        lamaran.lowongan?.posisi ?? 'Lowongan #${lamaran.lowonganId}';
    final perusahaan = lamaran.lowongan?.perusahaan;
    final pelamar = lamaran.user?.name;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              posisi,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            if (isAdmin && pelamar != null && pelamar.isNotEmpty) ...[
              _RowMeta(
                icon: Icons.person_outline_rounded,
                text: 'Pelamar: $pelamar',
              ),
              const SizedBox(height: 3),
            ],
            if (perusahaan != null && perusahaan.isNotEmpty) ...[
              _RowMeta(icon: Icons.business_rounded, text: perusahaan),
              const SizedBox(height: 3),
            ],
            _RowMeta(
              icon: Icons.notes_rounded,
              text: lamaran.deskripsiLamaran,
              maxLines: 3,
            ),
            const SizedBox(height: 4),
            _RowMeta(
              icon: Icons.schedule_rounded,
              text: formatTanggal(lamaran.createdAt),
            ),
            if (lamaran.hasCv || onEdit != null || onDelete != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (lamaran.hasCv)
                    OutlinedButton.icon(
                      onPressed: () => openUrl(lamaran.cvUrl!),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Lihat CV'),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  if (onEdit != null)
                    OutlinedButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Ubah'),
                      style: OutlinedButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  if (onDelete != null)
                    OutlinedButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Hapus'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: const BorderSide(color: AppColors.danger),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RowMeta extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;

  const _RowMeta({required this.icon, required this.text, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 15, color: AppColors.textGrey),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textGrey,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
