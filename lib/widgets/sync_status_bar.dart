import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/connectivity_cubit.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../utils/helpers.dart';

class SyncStatusBar extends StatelessWidget {
  const SyncStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final isOnline = context.watch<ConnectivityCubit>().state;
    final lowonganState = context.watch<LowonganCubit>().state;
    final lamaranState = context.watch<LamaranCubit>().state;

    final isSyncing = lowonganState.isSyncing || lamaranState.isSyncing;
    final offline =
        !isOnline || lowonganState.isOffline || lamaranState.isOffline;
    final lastSync = lowonganState.lastSync ?? lamaranState.lastSync;

    final bgColor = offline ? AppColors.warning : AppColors.success;

    final statusText = isSyncing
        ? 'Menyinkronkan data...'
        : offline
        ? 'Mode Offline – menampilkan data tersimpan'
        : 'Online';

    return Container(
      width: double.infinity,
      color: bgColor,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      child: Row(
        children: [
          if (isSyncing)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          else
            Icon(
              offline ? Icons.cloud_off_rounded : Icons.cloud_done_rounded,
              color: Colors.white,
              size: 16,
            ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Sinkron: ${formatTanggal(lastSync)}',
            style: const TextStyle(color: Colors.white, fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
