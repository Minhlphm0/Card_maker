import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:gal/gal.dart';

class CardExportService {
  Future<Uint8List> renderPng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3,
  }) async {
    final boundaryContext = boundaryKey.currentContext;
    if (boundaryContext == null) {
      throw StateError('Thiệp chưa sẵn sàng để xuất ảnh.');
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!boundaryContext.mounted) {
      throw StateError('Màn hình xem trước đã đóng trước khi xuất ảnh.');
    }
    final renderObject = boundaryContext.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) {
      throw StateError('Không tìm thấy vùng thiệp cần xuất.');
    }
    final image = await renderObject.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Không thể mã hóa thiệp thành PNG.');
      }
      return byteData.buffer.asUint8List(
        byteData.offsetInBytes,
        byteData.lengthInBytes,
      );
    } finally {
      image.dispose();
    }
  }

  Future<void> saveToGallery(
    Uint8List pngBytes, {
    required String fileName,
  }) async {
    if (kIsWeb) {
      throw UnsupportedError('Trình duyệt không có thư viện ảnh của thiết bị.');
    }
    var hasAccess = await Gal.hasAccess();
    if (!hasAccess) hasAccess = await Gal.requestAccess();
    if (!hasAccess) {
      throw StateError('Bạn chưa cấp quyền lưu ảnh vào thư viện.');
    }
    await Gal.putImageBytes(pngBytes, name: fileName.replaceAll('.png', ''));
  }

  String createFileName([DateTime? dateTime]) {
    final date = dateTime ?? DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    return 'cardmaker_${date.year}${two(date.month)}${two(date.day)}_${two(date.hour)}${two(date.minute)}${two(date.second)}.png';
  }
}
