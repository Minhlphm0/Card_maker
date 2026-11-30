import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/card_element.dart';
import '../models/card_model.dart';
import '../theme/app_theme.dart';
import '../widgets/paper_icon.dart';
import '../widgets/template_art.dart';

class MyCardsScreen extends StatelessWidget {
  const MyCardsScreen({
    super.key,
    required this.cards,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
    required this.onCopy,
    required this.onRename,
    required this.onRetry,
    required this.retryToken,
  });

  final Stream<List<CardModel>> cards;
  final VoidCallback onCreate;
  final ValueChanged<CardModel> onEdit, onDelete, onCopy;
  final Future<void> Function(CardModel card, String title) onRename;
  final VoidCallback onRetry;
  final int retryToken;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Thiệp của tôi',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<CardModel>>(
            key: ValueKey(retryToken),
            stream: cards,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                debugPrint('My Cards Firestore error: ${snapshot.error}');
                if (snapshot.stackTrace != null) {
                  debugPrintStack(stackTrace: snapshot.stackTrace);
                }
                return _status(
                  icon: Icons.cloud_off_outlined,
                  title: 'Không thể tải thiệp.\nVui lòng thử lại.',
                  subtitle: kDebugMode ? snapshot.error.toString() : null,
                  action: FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                );
              }
              if (snapshot.connectionState == ConnectionState.waiting &&
                  !snapshot.hasData) {
                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Đang tải thiệp...'),
                    ],
                  ),
                );
              }
              final items = snapshot.data ?? const <CardModel>[];
              if (items.isEmpty) {
                return _status(
                  icon: Icons.auto_awesome,
                  title: 'Bạn chưa có thiệp nào',
                  subtitle: 'Bắt đầu thiết kế một tấm thiệp của riêng bạn nhé!',
                  action: FilledButton.icon(
                    onPressed: onCreate,
                    icon: const Icon(Icons.add),
                    label: const Text('Tạo thiệp đầu tiên'),
                  ),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  childAspectRatio: .72,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (context, index) {
                  final card = items[index];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: () => onEdit(card),
                                child: _CardThumbnail(card: card),
                              ),
                            ),
                            Positioned(
                              right: 4,
                              top: 4,
                              child: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'edit') {
                                    onEdit(card);
                                  } else if (value == 'delete') {
                                    await _confirmDelete(context, card);
                                  } else if (value == 'rename') {
                                    await _rename(context, card);
                                  } else if (value == 'copy') {
                                    onCopy(card);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Chỉnh sửa'),
                                  ),
                                  PopupMenuItem(
                                    value: 'rename',
                                    child: Text('Đổi tên'),
                                  ),
                                  PopupMenuItem(
                                    value: 'copy',
                                    child: Text('Sao chép'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Xóa'),
                                  ),
                                ],
                                child: const CircleAvatar(
                                  radius: 17,
                                  backgroundColor: Colors.white,
                                  child: Icon(Icons.more_horiz, size: 19),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${card.updatedAt.day}/${card.updatedAt.month}/${card.updatedAt.year} · ${card.template.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _status({
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget action,
  }) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: const Color(0xFFECE5FC),
            borderRadius: BorderRadius.circular(40),
          ),
          child: const Center(child: PaperIcon(PaperKind.envelope, size: 72)),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          SelectableText(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: kDebugMode ? Colors.deepOrange.shade900 : AppTheme.muted,
              fontSize: kDebugMode ? 11 : 14,
            ),
          ),
        ],
        const SizedBox(height: 20),
        action,
      ],
    ),
  );

  Future<void> _confirmDelete(BuildContext context, CardModel card) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa thiệp'),
        content: const Text('Bạn có chắc muốn xóa thiệp này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) onDelete(card);
  }

  Future<void> _rename(BuildContext context, CardModel card) async {
    final controller = TextEditingController(text: card.title);
    final title = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đổi tên thiệp'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Tên thiệp'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    if (title != null && title.isNotEmpty) {
      try {
        await onRename(card, title);
        if (context.mounted) _message(context, 'Đã cập nhật tên thiệp.');
      } catch (error) {
        if (context.mounted) {
          _message(context, 'Không thể cập nhật thiệp. Vui lòng thử lại.');
        }
      }
    }
  }
}

class _CardThumbnail extends StatelessWidget {
  const _CardThumbnail({required this.card});
  final CardModel card;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(17),
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: card.backgroundColors,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: TemplateCanvasDecoration(
              template: card.template,
              colors: card.backgroundColors,
            ),
          ),
          for (final element in card.elements)
            Align(
              alignment: Alignment(
                element.position.dx * 2 - 1,
                element.position.dy * 2 - 1,
              ),
              child: _ThumbnailElement(element: element),
            ),
        ],
      ),
    ),
  );
}

class _ThumbnailElement extends StatelessWidget {
  const _ThumbnailElement({required this.element});
  final CardElement element;
  @override
  Widget build(BuildContext context) {
    if (element.kind == ElementKind.image) {
      if (element.imageBytes != null) {
        return Image.memory(
          element.imageBytes!,
          width: 72,
          height: 54,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image),
        );
      }
    }
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(
        element.content,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: element.color,
          fontSize: element.kind == ElementKind.text ? 12 : 17,
          fontWeight: element.kind == ElementKind.text
              ? FontWeight.w700
              : FontWeight.normal,
        ),
      ),
    );
  }
}

void _message(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
