import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_theme.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

void showMessage(String text, {bool isError = false}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
}

const allowedCvExtensions = ['pdf', 'doc', 'docx'];

const maxCvSize = 2 * 1024 * 1024;

String fileExtension(String fileName) {
  if (!fileName.contains('.')) return '';
  return fileName.split('.').last.toLowerCase();
}

bool isAllowedCv(String fileName) {
  return allowedCvExtensions.contains(fileExtension(fileName));
}

IconData fileIcon(String fileName) {
  switch (fileExtension(fileName)) {
    case 'pdf':
      return Icons.picture_as_pdf_rounded;
    case 'doc':
    case 'docx':
      return Icons.description_rounded;
    default:
      return Icons.insert_drive_file_rounded;
  }
}

Color fileColor(String fileName) {
  switch (fileExtension(fileName)) {
    case 'pdf':
      return const Color(0xFFD32F2F);
    case 'doc':
    case 'docx':
      return const Color(0xFF1565C0);
    default:
      return AppColors.primary;
  }
}

Future<void> openUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) {
    showMessage('Alamat file CV tidak valid.', isError: true);
    return;
  }
  final success = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!success) {
    showMessage('Tidak bisa membuka file CV.', isError: true);
  }
}

String formatRupiah(int? nominal) {
  if (nominal == null) return '-';
  final negative = nominal < 0;
  final digits = nominal.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}Rp $buffer';
}

String formatTanggal(DateTime? date) {
  if (date == null) return '-';
  final local = date.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final m = local.month.toString().padLeft(2, '0');
  final y = local.year.toString();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '$d/$m/$y $hh:$mm';
}

int? parseInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
