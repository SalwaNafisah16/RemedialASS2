import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/lamaran_cubit.dart';
import '../cubits/lamaran_state.dart';
import '../cubits/lowongan_cubit.dart';
import '../models/lamaran.dart';
import '../models/lowongan.dart';
import '../models/upload_file.dart';
import '../utils/helpers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/gradient_button.dart';

class LamaranFormPage extends StatefulWidget {
  final Lamaran? lamaran;
  final int? initialLowonganId;

  const LamaranFormPage({super.key, this.lamaran, this.initialLowonganId});

  @override
  State<LamaranFormPage> createState() => _LamaranFormPageState();
}

class _LamaranFormPageState extends State<LamaranFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _deskripsiController;

  int? _selectedLowonganId;
  UploadFile? _pickedCv;

  bool get isEdit => widget.lamaran != null;

  @override
  void initState() {
    super.initState();
    _deskripsiController = TextEditingController(
      text: widget.lamaran?.deskripsiLamaran ?? '',
    );
    _selectedLowonganId =
        widget.lamaran?.lowonganId ?? widget.initialLowonganId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lowonganCubit = context.read<LowonganCubit>();
      if (lowonganCubit.state.items.isEmpty) {
        lowonganCubit.loadLowongan();
      }
    });
  }

  @override
  void dispose() {
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickCvFile() async {
    final picked = await FilePicker.pickFile();
    if (picked == null) return;

    if (!isAllowedCv(picked.name)) {
      showMessage(
        'Format file tidak didukung. Gunakan file PDF, DOC, atau DOCX.',
        isError: true,
      );
      return;
    }

    final bytes = await picked.readAsBytes();
    if (bytes.length > maxCvSize) {
      showMessage('Ukuran file CV maksimal 2 MB.', isError: true);
      return;
    }

    setState(() {
      _pickedCv = UploadFile(name: picked.name, bytes: bytes);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!isEdit && _pickedCv == null) {
      showMessage('Pilih file CV terlebih dahulu.', isError: true);
      return;
    }
    if (_selectedLowonganId == null) {
      showMessage('Silakan pilih lowongan terlebih dahulu.', isError: true);
      return;
    }

    final cubit = context.read<LamaranCubit>();
    final deskripsi = _deskripsiController.text.trim();
    final bool success;

    if (isEdit) {
      success = await cubit.updateLamaran(
        widget.lamaran!.id,
        lowonganId: _selectedLowonganId!,
        deskripsiLamaran: deskripsi,
        cv: _pickedCv,
      );
    } else {
      success = await cubit.createLamaran(
        lowonganId: _selectedLowonganId!,
        deskripsiLamaran: deskripsi,
        cv: _pickedCv,
      );
    }

    if (success && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lowonganList = List<Lowongan>.from(
      context.watch<LowonganCubit>().state.items,
    );

    if (_selectedLowonganId != null &&
        !lowonganList.any((e) => e.id == _selectedLowonganId) &&
        widget.lamaran?.lowongan != null) {
      lowonganList.insert(0, widget.lamaran!.lowongan!);
    }

    final dropdownValue = lowonganList.any((e) => e.id == _selectedLowonganId)
        ? _selectedLowonganId
        : null;

    final existingCvName = widget.lamaran?.namaCv;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Lamaran' : 'Kirim Lamaran')),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: dropdownValue,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Pilih Lowongan *',
                          prefixIcon: Icon(
                            Icons.work_outline_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        items: lowonganList.map((item) {
                          return DropdownMenuItem<int>(
                            value: item.id,
                            child: Text(
                              '${item.posisi} – ${item.perusahaan}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedLowonganId = value);
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Lowongan wajib dipilih';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        controller: _deskripsiController,
                        label: 'Deskripsi Lamaran *',
                        hint: 'Ceritakan pengalaman, keahlian, dan alasan Anda melamar...',
                        icon: Icons.notes_rounded,
                        maxLines: 6,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Deskripsi lamaran wajib diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'File CV (PDF, DOC, DOCX • maks. 2 MB)',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (_pickedCv != null)
                        _FilePreviewTile(
                          fileName: _pickedCv!.name,
                          subtitle:
                              '${_pickedCv!.sizeText} • file baru dipilih',
                          onRemove: () => setState(() => _pickedCv = null),
                        )
                      else if (isEdit &&
                          existingCvName != null &&
                          existingCvName.isNotEmpty)
                        _FilePreviewTile(
                          fileName: existingCvName,
                          subtitle:
                              'CV saat ini (pilih file baru untuk mengganti)',
                        ),

                      if (_pickedCv != null ||
                          (isEdit &&
                              existingCvName != null &&
                              existingCvName.isNotEmpty))
                        const SizedBox(height: 12),

                      OutlinedButton.icon(
                        onPressed: _pickCvFile,
                        icon: Icon(
                          _pickedCv != null ||
                                  (isEdit && existingCvName != null)
                              ? Icons.swap_horiz_rounded
                              : Icons.cloud_upload_outlined,
                        ),
                        label: Text(
                          _pickedCv != null ||
                                  (isEdit && existingCvName != null)
                              ? 'Ganti File CV'
                              : 'Pilih File CV',
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),

              BlocBuilder<LamaranCubit, LamaranState>(
                builder: (context, state) {
                  return GradientButton(
                    text: isEdit ? 'Simpan Perubahan' : 'Kirim Lamaran',
                    icon: isEdit ? Icons.save_rounded : Icons.send_rounded,
                    isLoading: state.isSaving,
                    onPressed: _submit,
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

class _FilePreviewTile extends StatelessWidget {
  final String fileName;
  final String subtitle;
  final VoidCallback? onRemove;

  const _FilePreviewTile({
    required this.fileName,
    required this.subtitle,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final color = fileColor(fileName);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(fileIcon(fileName), color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          if (onRemove != null)
            IconButton(
              tooltip: 'Batal pilih file',
              icon: const Icon(Icons.close_rounded, color: AppColors.danger),
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}
