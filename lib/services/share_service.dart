import 'dart:ui' show Rect;
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'share_file_provider.dart';

class ShareService {
  Future<ShareResult> sharePng(
    Uint8List pngBytes, {
    required String fileName,
    String? title,
    Rect? sharePositionOrigin,
  }) async {
    final file = await createShareFile(pngBytes, fileName);
    return SharePlus.instance.share(
      ShareParams(
        files: [file],
        fileNameOverrides: [fileName],
        title: title ?? 'Chia sẻ thiệp CardMaker',
        text: 'Thiệp được tạo bằng CardMaker',
        sharePositionOrigin: sharePositionOrigin,
        downloadFallbackEnabled: true,
      ),
    );
  }
}
