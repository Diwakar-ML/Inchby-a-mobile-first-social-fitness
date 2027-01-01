import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

/// Cross-platform helper for sharing plain text (WhatsApp / Baton Link)
/// and crisp 3x PNG story cards without relying on dart:io on Web.
class ShareHelper {
  static Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject),
    );
  }

  static Future<void> sharePngBytes({
    required Uint8List bytes,
    required String filename,
    required String caption,
  }) async {
    final file = XFile.fromData(
      bytes,
      mimeType: 'image/png',
      name: filename,
    );
    await SharePlus.instance.share(
      ShareParams(
        files: [file],
        text: caption,
      ),
    );
  }
}
