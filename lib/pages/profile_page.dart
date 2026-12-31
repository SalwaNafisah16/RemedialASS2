import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../cubits/theme_cubit.dart';
import '../utils/helpers.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text(
          'Sesi login dan data lamaran lokal akan dihapus dari perangkat ini. Lanjutkan logout?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;
    await context.read<LamaranCubit>().clearLocal();
    if (!context.mounted) return;
    await context.read<AuthCubit>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState.user;
    final isDark = context.watch<ThemeCubit>().isDark;
    final lastSync =
        context.watch<LowonganCubit>().state.lastSync ??
        context.watch<LamaranCubit>().state.lastSync;

    if (user == null) return const SizedBox.shrink();

    final initial = user.name.trim().isEmpty
        ? '?'
        : user.name.trim()[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(color: AppColors.textGrey),
                ),
                const SizedBox(height: 10),
                Chip(
                  avatar: Icon(
                    user.isAdmin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.badge_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  label: Text(user.roleLabel),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                ),
                title: const Text('Mode Gelap'),
                subtitle: Text(isDark ? 'Aktif (tersimpan)' : 'Nonaktif'),
                value: isDark,
                onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.storage_rounded),
                title: const Text('Penyimpanan Lokal'),
                subtitle: Text(
                  kIsWeb
                      ? 'SharedPreferences (Web Storage)'
                      : 'SQLite (jobfinder.db)',
                ),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.dns_outlined),
                title: Text('Alamat Server API'),
                subtitle: Text(ApiConfig.baseUrl),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.sync_rounded),
                title: const Text('Sinkronisasi Terakhir'),
                subtitle: Text(formatTanggal(lastSync)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            onPressed: authState.isLoading
                ? null
                : () => _confirmLogout(context),
            icon: authState.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
