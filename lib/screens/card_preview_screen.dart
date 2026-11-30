import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../models/card_element.dart';
import '../models/card_template.dart';
import '../services/card_export_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/template_art.dart';

class CardPreviewScreen extends StatefulWidget {
  const CardPreviewScreen({
    super.key,
    required this.template,
    required this.elements,
    required this.colors,
    required this.onSave,
  });
  final CardTemplate template;
  final List<CardElement> elements;
  final List<Color> colors;
  final Future<void> Function() onSave;
  @override
  State<CardPreviewScreen> createState() => _CardPreviewScreenState();
}

class _CardPreviewScreenState extends State<CardPreviewScreen> {
  final _boundaryKey = GlobalKey();
  final _exportService = CardExportService();
  final _shareService = ShareService();
  bool _working = false;

  Future<Uint8List> _render() => _exportService.renderPng(_boundaryKey);

  Future<void> _savePng() async {
    setState(() => _working = true);
    try {
      final bytes = await _render();
      final fileName = _exportService.createFileName();
      if (kIsWeb) {
        await _shareService.sharePng(
          bytes,
          fileName: fileName,
          sharePositionOrigin: _shareOrigin(),
        );
        _toast('Đã tạo PNG để tải xuống hoặc chia sẻ.');
      } else {
        await _exportService.saveToGallery(bytes, fileName: fileName);
        _toast('Đã lưu thiệp vào thư viện ảnh.');
      }
    } catch (error) {
      _toast('Không thể lưu ảnh: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _saveDesign() async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await widget.onSave();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _share() async {
    setState(() => _working = true);
    try {
      final bytes = await _render();
      final result = await _shareService.sharePng(
        bytes,
        fileName: _exportService.createFileName(),
        sharePositionOrigin: _shareOrigin(),
      );
      final message = switch (result.status) {
        ShareResultStatus.dismissed => 'Đã đóng bảng chia sẻ.',
        ShareResultStatus.success => 'Đã chia sẻ thiệp.',
        ShareResultStatus.unavailable => 'Đã tạo PNG để chia sẻ.',
      };
      _toast(message);
    } catch (error) {
      _toast('Không thể chia sẻ thiệp: $error');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Rect? _shareOrigin() {
    return Offset.zero & MediaQuery.sizeOf(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Xem trước'),
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 10,
                  ),
                  child: AspectRatio(
                    aspectRatio: .8,
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: widget.colors,
                          ),
                          borderRadius: BorderRadius.circular(26),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: TemplateCanvasDecoration(
                                  template: widget.template,
                                  colors: widget.colors,
                                ),
                              ),
                            ),
                            for (final element in widget.elements)
                              Align(
                                alignment: Alignment(
                                  element.position.dx * 2 - 1,
                                  element.position.dy * 2 - 1,
                                ),
                                child: _PreviewElement(element: element),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _working ? null : _saveDesign,
                    icon: _working
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Lưu bản thiết kế'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _working ? null : _savePng,
                        icon: _working
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                kIsWeb
                                    ? Icons.download_outlined
                                    : Icons.photo_library_outlined,
                              ),
                        label: Text(kIsWeb ? 'Tải PNG' : 'Lưu ảnh'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _working ? null : _share,
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('Chia sẻ'),
                      ),
                    ),
                  ],
                ),
                if (_working) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                  const SizedBox(height: 4),
                  const Text(
                    'Đang xuất thiệp...',
                    style: TextStyle(fontSize: 12, color: AppTheme.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PreviewElement extends StatelessWidget {
  const _PreviewElement({required this.element});
  final CardElement element;
  @override
  Widget build(BuildContext context) {
    if (element.kind == ElementKind.image) {
      final bytes = element.imageBytes;
      return Container(
        width: element.width,
        height: element.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.white, width: 5),
          borderRadius: BorderRadius.circular(9),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: bytes == null
            ? DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFF5C7CE),
                      Color(0xFFDBCDF2),
                      Color(0xFFB8D9D0),
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    element.content,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: element.color,
                      fontSize: element.fontSize,
                    ),
                  ),
                ),
              )
            : Image.memory(
                bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, error, stack) => const ColoredBox(
                  color: Color(0xFFECEAF2),
                  child: Icon(Icons.broken_image_outlined),
                ),
              ),
      );
    }
    return Text(
      element.content,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: element.color,
        fontSize: element.fontSize,
        fontWeight: element.kind == ElementKind.text
            ? FontWeight.w700
            : FontWeight.normal,
        height: 1.12,
      ),
    );
  }
}
