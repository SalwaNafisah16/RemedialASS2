import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/lamaran_state.dart';
import '../models/lamaran.dart';
import '../widgets/info_view.dart';
import '../widgets/lamaran_card.dart';
import 'lamaran_form_page.dart';

class LamaranListPage extends StatelessWidget {
  const LamaranListPage({super.key});

  Future<void> _confirmDelete(BuildContext context, Lamaran item) async {
    final posisi = item.lowongan?.posisi ?? 'Lowongan #${item.lowonganId}';
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: AppColors.danger,
          size: 44,
        ),
        title: const Text('Hapus Lamaran?'),
        content: Text(
          'Lamaran untuk posisi "$posisi" akan dihapus permanen.',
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
    await context.read<LamaranCubit>().deleteLamaran(item.id);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final isAdmin = user?.isAdmin ?? false;

    return Scaffold(
      floatingActionButton: !isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_lamaran',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LamaranFormPage()),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Kirim Lamaran'),
            )
          : null,
      body: BlocBuilder<LamaranCubit, LamaranState>(
        builder: (context, state) {
          final cubit = context.read<LamaranCubit>();

          if (state.isLoading && state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorText != null && state.items.isEmpty) {
            return InfoView(
              icon: Icons.cloud_off_rounded,
              title: 'Gagal terhubung ke server',
              subtitle: state.errorText!,
              buttonText: 'Coba Lagi',
              onPressed: cubit.loadLamaran,
            );
          }

          if (state.items.isEmpty) {
            return RefreshIndicator(
              onRefresh: cubit.loadLamaran,
              child: ListView(
                children: [
                  const SizedBox(height: 60),
                  InfoView(
                    icon: Icons.description_outlined,
                    title: isAdmin
                        ? 'Belum ada lamaran masuk'
                        : 'Belum ada lamaran',
                    subtitle: isAdmin
                        ? 'Daftar lamaran dari para pelamar akan muncul di sini.'
                        : 'Tekan tombol "Kirim Lamaran" untuk melamar lowongan kerja.',
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: cubit.loadLamaran,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 88),
              itemCount: state.items.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isAdmin
                              ? 'Semua Lamaran (${state.items.length})'
                              : 'Lamaran Saya (${state.items.length})',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final item = state.items[index - 1];
                final isOwner = user != null && item.userId == user.id;

                return LamaranCard(
                  lamaran: item,
                  isAdmin: isAdmin,
                  onEdit: (!isAdmin && isOwner)
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LamaranFormPage(lamaran: item),
                            ),
                          );
                        }
                      : null,
                  onDelete: (isAdmin || isOwner)
                      ? () => _confirmDelete(context, item)
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}
