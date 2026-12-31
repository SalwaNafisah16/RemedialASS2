import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/auth_cubit.dart';
import '../cubits/lowongan_cubit.dart';
import '../cubits/lowongan_state.dart';
import '../widgets/info_view.dart';
import '../widgets/lowongan_card.dart';
import 'lowongan_detail_page.dart';
import 'lowongan_form_page.dart';

class LowonganListPage extends StatefulWidget {
  final bool isGuestMode;

  const LowonganListPage({super.key, this.isGuestMode = false});

  @override
  State<LowonganListPage> createState() => _LowonganListPageState();
}

class _LowonganListPageState extends State<LowonganListPage> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<LowonganCubit>().searchLowongan(value);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<LowonganCubit>().searchLowongan('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        !widget.isGuestMode && context.watch<AuthCubit>().state.isAdmin;

    return Scaffold(
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              heroTag: 'fab_lowongan',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LowonganFormPage()),
                );
              },
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Lowongan'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {});
                _onSearchChanged(value);
              },
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                _debounce?.cancel();
                context.read<LowonganCubit>().searchLowongan(value);
              },
              decoration: InputDecoration(
                hintText: 'Cari posisi, perusahaan, atau lokasi kerja',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _clearSearch,
                      )
                    : null,
              ),
            ),
          ),

          Expanded(
            child: BlocBuilder<LowonganCubit, LowonganState>(
              builder: (context, state) {
                final cubit = context.read<LowonganCubit>();

                if (state.isLoading && state.items.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.errorText != null && state.items.isEmpty) {
                  return InfoView(
                    icon: Icons.cloud_off_rounded,
                    title: 'Gagal terhubung ke server',
                    subtitle: state.errorText!,
                    buttonText: 'Coba Lagi',
                    onPressed: () =>
                        cubit.loadLowongan(search: _searchController.text),
                  );
                }

                if (state.items.isEmpty) {
                  final hasQuery = _searchController.text.trim().isNotEmpty;
                  return RefreshIndicator(
                    onRefresh: () =>
                        cubit.loadLowongan(search: _searchController.text),
                    child: ListView(
                      children: [
                        const SizedBox(height: 60),
                        InfoView(
                          icon: Icons.work_off_outlined,
                          title: hasQuery
                              ? 'Lowongan tidak ditemukan'
                              : 'Belum ada lowongan',
                          subtitle: hasQuery
                              ? 'Coba kata kunci posisi, perusahaan, atau kecamatan lain.'
                              : 'Data lowongan kerja belum tersedia.',
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      cubit.loadLowongan(search: _searchController.text),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 88),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final item = state.items[index];
                      return LowonganCard(
                        lowongan: item,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LowonganDetailPage(
                                lowongan: item,
                                isGuestMode: widget.isGuestMode,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
