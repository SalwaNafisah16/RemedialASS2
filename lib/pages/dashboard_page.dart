import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../widgets/info_view.dart';
import '../widgets/lamaran_card.dart';

class DashboardPage extends StatelessWidget {
  final ValueChanged<int> onSelectTab;

  const DashboardPage({super.key, required this.onSelectTab});

  Future<void> _refresh(BuildContext context) async {
    await Future.wait([
      context.read<LowonganCubit>().syncLowongan(),
      context.read<LamaranCubit>().syncLamaran(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;
    final lowonganState = context.watch<LowonganCubit>().state;
    final lamaranState = context.watch<LamaranCubit>().state;

    if (user == null) {
      return const SizedBox.shrink();
    }

    final isAdmin = user.isAdmin;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: isDark
                  ? AppColors.darkGreetingGradient
                  : AppColors.mainGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (isDark ? AppColors.primary : Colors.white)
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.work_outline_rounded,
                    color: isDark ? AppColors.primary : Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${user.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isDark ? AppColors.textDark : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.roleLabel,
                        style: TextStyle(
                          color: isDark ? AppColors.primary : Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          if (isAdmin) ...[
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.work_outline_rounded,
                    iconColor: AppColors.primary,
                    count: '${lowonganState.items.length}',
                    label: 'Lowongan',
                    onTap: () => onSelectTab(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFF00897B),
                    count: '${lamaranState.items.length}',
                    label: 'Lamaran',
                    onTap: () => onSelectTab(2),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Lamaran Terbaru',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => onSelectTab(2),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (lamaranState.isLoading && lamaranState.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (lamaranState.errorText != null &&
                lamaranState.items.isEmpty)
              InfoView(
                icon: Icons.cloud_off_rounded,
                title: 'Gagal terhubung ke server',
                subtitle: lamaranState.errorText!,
                buttonText: 'Coba Lagi',
                onPressed: () => _refresh(context),
              )
            else if (lamaranState.items.isEmpty)
              const InfoView(
                icon: Icons.inbox_outlined,
                title: 'Belum ada lamaran masuk',
                subtitle: 'Lamaran dari pencari kerja akan tampil di sini.',
              )
            else
              ...lamaranState.items
                  .take(5)
                  .map((item) => LamaranCard(lamaran: item, isAdmin: true)),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lamaran Saya (${lamaranState.items.length})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => onSelectTab(1),
                  child: const Text('Cari Lowongan'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (lamaranState.isLoading && lamaranState.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (lamaranState.errorText != null &&
                lamaranState.items.isEmpty)
              InfoView(
                icon: Icons.cloud_off_rounded,
                title: 'Gagal terhubung ke server',
                subtitle: lamaranState.errorText!,
                buttonText: 'Coba Lagi',
                onPressed: () => _refresh(context),
              )
            else if (lamaranState.items.isEmpty)
              InfoView(
                icon: Icons.description_outlined,
                title: 'Belum ada lamaran',
                subtitle: 'Jelajahi daftar lowongan kerja dan kirim lamaran pertama Anda.',
                buttonText: 'Lihat Lowongan',
                onPressed: () => onSelectTab(1),
              )
            else
              ...lamaranState.items.map(
                (item) => LamaranCard(lamaran: item, isAdmin: false),
              ),
          ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String count;
  final String label;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.count,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
