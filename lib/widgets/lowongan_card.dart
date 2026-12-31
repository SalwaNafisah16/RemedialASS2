import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/lowongan.dart';
import '../utils/helpers.dart';

class LowonganCard extends StatelessWidget {
  final Lowongan lowongan;
  final VoidCallback onTap;

  const LowonganCard({super.key, required this.lowongan, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent =
        AppColors.cardColors[lowongan.id % AppColors.cardColors.length];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.work_outline_rounded,
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lowongan.posisi,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _InfoRow(
                      icon: Icons.business_rounded,
                      text: lowongan.perusahaan,
                    ),
                    const SizedBox(height: 3),
                    _InfoRow(
                      icon: Icons.location_on_outlined,
                      text: lowongan.lokasiKerja,
                    ),
                    const SizedBox(height: 3),
                    _InfoRow(
                      icon: Icons.payments_outlined,
                      text: 'Gaji: ${formatRupiah(lowongan.gaji)}',
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.textGrey),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
        ),
      ],
    );
  }
}
