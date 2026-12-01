import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../AuthService/AuthService.dart';
import '../../state/app_state.dart';

class InvoicePdfService {
  /// Only downloads the invoice PDF to device storage without opening the share sheet.
  static Future<void> downloadInvoicePdf({
    required BuildContext context,
    required AuthService authService,
    required String invoiceId,
    required AppState s,
  }) async {
    final cleanId = invoiceId.trim();
    if (cleanId.isEmpty) {
      s.info('Invoice ID is missing');
      return;
    }

    s.info('Downloading invoice PDF...');

    try {
      final result = await authService.downloadInvoicePdfData(id: cleanId);
      final bytes = result.bytes;
      final fileName = result.fileName;

      String savedLocation = '';

      // 1. On Android, try saving to public Downloads folder first
      if (Platform.isAndroid) {
        try {
          final downloadDir = Directory('/storage/emulated/0/Download');
          if (await downloadDir.exists()) {
            final publicFile = File('${downloadDir.path}/$fileName');
            await publicFile.writeAsBytes(bytes);
            savedLocation = 'Downloads';
          }
        } catch (_) {}
      }

      // 2. On other platforms or fallback, save to downloads / documents
      if (savedLocation.isEmpty) {
        try {
          final dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
          final file = File('${dir.path}/$fileName');
          await file.writeAsBytes(bytes);
          savedLocation = 'device storage';
        } catch (_) {
          final docDir = await getApplicationDocumentsDirectory();
          final file = File('${docDir.path}/$fileName');
          await file.writeAsBytes(bytes);
          savedLocation = 'documents';
        }
      }

      s.info('Invoice downloaded successfully ($fileName)');
    } catch (e) {
      s.info('Failed to download invoice PDF: $e');
    }
  }

  /// Downloads the invoice PDF and opens the system Share sheet (WhatsApp, Drive, etc.).
  static Future<void> shareInvoicePdf({
    required BuildContext context,
    required AuthService authService,
    required String invoiceId,
    required AppState s,
  }) async {
    final cleanId = invoiceId.trim();
    if (cleanId.isEmpty) {
      s.info('Invoice ID is missing');
      return;
    }

    s.info('Preparing invoice to share...');

    try {
      final result = await authService.downloadInvoicePdfData(id: cleanId);
      final bytes = result.bytes;
      final fileName = result.fileName;

      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsBytes(bytes);

      final box = context.mounted ? context.findRenderObject() as RenderBox? : null;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(tempFile.path, mimeType: 'application/pdf', name: fileName)],
          fileNameOverrides: [fileName],
          subject: 'Invoice: $fileName',
          sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
        ),
      );
    } catch (e) {
      s.info('Failed to share invoice: $e');
    }
  }

  /// Backward compatible wrapper
  static Future<void> downloadAndShare({
    required BuildContext context,
    required AuthService authService,
    required String invoiceId,
    required AppState s,
    bool isShareOnly = false,
  }) async {
    if (isShareOnly) {
      await shareInvoicePdf(
        context: context,
        authService: authService,
        invoiceId: invoiceId,
        s: s,
      );
    } else {
      await downloadInvoicePdf(
        context: context,
        authService: authService,
        invoiceId: invoiceId,
        s: s,
      );
    }
  }
}
