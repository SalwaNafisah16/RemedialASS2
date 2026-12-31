import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../cubits/lowongan_state.dart';
import '../models/lowongan.dart';
import '../utils/helpers.dart';
import '../widgets/gradient_button.dart';
import 'lamaran_form_page.dart';
import 'lowongan_form_page.dart';

class LowonganDetailPage extends StatefulWidget {
  final Lowongan lowongan;
  final bool isGuestMode;

  const LowonganDetailPage({
    super.key,
    required this.lowongan,
    this.isGuestMode = false,
  });

  @override
  State<LowonganDetailPage> createState() => _LowonganDetailPageState();
}

class _LowonganDetailPageState extends State<LowonganDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<LowonganCubit>().loadDetail(widget.lowongan.id);
    });
  }

  Future<void> _confirmDelete(BuildContext context, Lowongan item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: AppColors.danger,
          size: 44,
        ),
        title: const Text('Hapus Lowongan?'),
        content: Text(
          'Lowongan "${item.posisi}" di ${item.perusahaan} akan dihapus permanen beserta lamaran terkait.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;
    final success = await context.read<LowonganCubit>().deleteLowongan(item.id);
    if (success && context.mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final isAdmin = !widget.isGuestMode && authState.isAdmin;
    final isPelamar = !widget.isGuestMode && authState.isLoggedIn && !isAdmin;

    return BlocBuilder<LowonganCubit, LowonganState>(
      builder: (context, state) {
        final current = state.items.firstWhere(
          (item) => item.id == widget.lowongan.id,
          orElse: () => widget.lowongan,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Lowongan'),
            actions: [
              if (isAdmin) ...[
                IconButton(
                  tooltip: 'Ubah Lowongan',
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LowonganFormPage(lowongan: current),
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Hapus Lowongan',
                  icon: const Icon(Icons.delete_rounded),
                  onPressed: () => _confirmDelete(context, current),
                ),
              ],
            ],
          ),
          body: Column(
            children: [
              if (state.isSaving) const LinearProgressIndicator(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<LowonganCubit>().loadDetail(current.id),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withValues(
                                        alpha: 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: const Icon(
                                      Icons.work_outline_rounded,
                                      color: AppColors.primary,
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          current.posisi,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          current.perusahaan,
                                          style: const TextStyle(
                                            fontSize: 14.5,
                                            color: AppColors.textGrey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 28),
                              _DetailRow(
                                icon: Icons.location_on_outlined,
                                label: 'Lokasi Kerja',
                                value: current.lokasiKerja,
                              ),
                              const SizedBox(height: 12),
                              _DetailRow(
                                icon: Icons.payments_outlined,
                                label: 'Gaji',
                                value: formatRupiah(current.gaji),
                              ),
                              const SizedBox(height: 12),
                              _DetailRow(
                                icon: Icons.calendar_today_rounded,
                                label: 'Dipublikasikan',
                                value: formatTanggal(current.createdAt),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.notes_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Deskripsi Pekerjaan',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              Text(
                                (current.deskripsi != null &&
                                        current.deskripsi!.trim().isNotEmpty)
                                    ? current.deskripsi!
                                    : 'Belum ada deskripsi tambahan untuk lowongan ini.',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (isPelamar) ...[
                        const SizedBox(height: 22),
                        GradientButton(
                          text: 'Lamar Lowongan Ini',
                          icon: Icons.send_rounded,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LamaranFormPage(
                                  initialLowonganId: current.id,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
