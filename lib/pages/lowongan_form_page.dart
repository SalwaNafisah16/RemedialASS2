import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/lowongan_cubit.dart';
import '../cubits/lowongan_state.dart';
import '../models/lowongan.dart';
import '../widgets/app_text_field.dart';
import '../widgets/gradient_button.dart';

class LowonganFormPage extends StatefulWidget {
  final Lowongan? lowongan;

  const LowonganFormPage({super.key, this.lowongan});

  @override
  State<LowonganFormPage> createState() => _LowonganFormPageState();
}

class _LowonganFormPageState extends State<LowonganFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _posisiController;
  late final TextEditingController _perusahaanController;
  late final TextEditingController _lokasiController;
  late final TextEditingController _gajiController;
  late final TextEditingController _deskripsiController;

  bool get isEdit => widget.lowongan != null;

  @override
  void initState() {
    super.initState();
    final item = widget.lowongan;
    _posisiController = TextEditingController(text: item?.posisi ?? '');
    _perusahaanController = TextEditingController(text: item?.perusahaan ?? '');
    _lokasiController = TextEditingController(text: item?.lokasiKerja ?? '');
    _gajiController = TextEditingController(
      text: item?.gaji != null ? item!.gaji.toString() : '',
    );
    _deskripsiController = TextEditingController(text: item?.deskripsi ?? '');
  }

  @override
  void dispose() {
    _posisiController.dispose();
    _perusahaanController.dispose();
    _lokasiController.dispose();
    _gajiController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final posisi = _posisiController.text.trim();
    final perusahaan = _perusahaanController.text.trim();
    final lokasiKerja = _lokasiController.text.trim();
    final deskripsi = _deskripsiController.text.trim();
    final gajiText = _gajiController.text.trim();
    final gaji = gajiText.isEmpty ? null : int.tryParse(gajiText);

    final cubit = context.read<LowonganCubit>();
    final bool success;

    if (isEdit) {
      success = await cubit.updateLowongan(
        widget.lowongan!.id,
        posisi: posisi,
        perusahaan: perusahaan,
        lokasiKerja: lokasiKerja,
        deskripsi: deskripsi.isEmpty ? null : deskripsi,
        gaji: gaji,
      );
    } else {
      success = await cubit.createLowongan(
        posisi: posisi,
        perusahaan: perusahaan,
        lokasiKerja: lokasiKerja,
        deskripsi: deskripsi.isEmpty ? null : deskripsi,
        gaji: gaji,
      );
    }

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Lowongan' : 'Tambah Lowongan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _posisiController,
                        label: 'Posisi *',
                        hint: 'Contoh: Web Developer',
                        icon: Icons.work_outline_rounded,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Posisi wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _perusahaanController,
                        label: 'Perusahaan *',
                        hint: 'Contoh: CV Kreatif Digital',
                        icon: Icons.business_rounded,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Perusahaan wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _lokasiController,
                        label: 'Lokasi Kerja *',
                        hint: 'Contoh: Soreang / Cileunyi',
                        icon: Icons.location_on_outlined,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Lokasi kerja wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _gajiController,
                        label: 'Gaji (Rp, opsional)',
                        hint: 'Contoh: 4500000',
                        icon: Icons.payments_outlined,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }
                          final parsed = int.tryParse(value.trim());
                          if (parsed == null || parsed < 0) {
                            return 'Gaji harus berupa angka yang valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      AppTextField(
                        controller: _deskripsiController,
                        label: 'Deskripsi (opsional)',
                        hint: 'Tuliskan kualifikasi atau rincian pekerjaan...',
                        icon: Icons.notes_rounded,
                        maxLines: 5,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              BlocBuilder<LowonganCubit, LowonganState>(
                builder: (context, state) {
                  return GradientButton(
                    text: isEdit ? 'Simpan Perubahan' : 'Simpan Lowongan',
                    icon: isEdit
                        ? Icons.save_rounded
                        : Icons.add_circle_outline,
                    isLoading: state.isSaving,
                    onPressed: _save,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
