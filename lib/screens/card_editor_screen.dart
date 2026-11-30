import '../widgets/print_designs.dart';

import 'package:flutter/material.dart';

import '../models/card_element.dart';
import '../models/card_model.dart';
import '../models/card_template.dart';
import '../services/image_picker_service.dart';
import '../theme/app_theme.dart';
import '../widgets/template_art.dart';
import '../widgets/paper_icon.dart';
import '../widgets/sticker_picker.dart';
import 'card_preview_screen.dart';

class CardEditorScreen extends StatefulWidget {
  const CardEditorScreen({
    super.key,
    required this.template,
    required this.onSave,
    this.initialCard,
    this.onPersist,
  });
  final CardTemplate template;
  final ValueChanged<String> onSave;
  final CardModel? initialCard;
  final Future<String> Function(CardModel card)? onPersist;
  @override
  State<CardEditorScreen> createState() => _CardEditorScreenState();
}

class _CardEditorScreenState extends State<CardEditorScreen> {
  final imagePickerService = ImagePickerService();
  final elements = <CardElement>[];
  final undoStack = <List<CardElement>>[];
  final redoStack = <List<CardElement>>[];
  String? selected;
  bool isPickingImage = false;
  bool isSaving = false;
  int background = 0;
  late final backgrounds = <List<Color>>[
    widget.initialCard?.backgroundColors ?? widget.template.colors,
    if (widget.initialCard == null ||
        !_sameColors(
          widget.initialCard!.backgroundColors,
          widget.template.colors,
        ))
      widget.template.colors,
    [const Color(0xFFFFE0EA), const Color(0xFFFFF2DB)],
    [const Color(0xFFE0E8FF), const Color(0xFFF4E5FF)],
    [const Color(0xFFD8F0E4), const Color(0xFFFFF5D6)],
    [const Color(0xFFFFDDBF), const Color(0xFFFFE8ED)],
  ];
  String? cardId;

  static bool _sameColors(List<Color> a, List<Color> b) =>
      a.length == b.length &&
      List.generate(a.length, (i) => a[i] == b[i]).every((same) => same);

  @override
  void initState() {
    super.initState();
    final saved = widget.initialCard;
    cardId = saved?.id;
    if (saved != null) {
      elements.addAll(saved.elements.map(_copy));
      return;
    }
    if (widget.template.style == 'blank') return;
    elements.add(
      CardElement(
        id: '${widget.template.id}_headline',
        kind: ElementKind.text,
        content: widget.template.headline.isEmpty
            ? widget.template.name
            : widget.template.headline,
        position:
            printsByStyle[widget.template.style]?.anchor ??
            Offset(.5, widget.template.style == 'photo' ? .78 : .53),
        color:
            printsByStyle[widget.template.style]?.ink ??
            (widget.template.style == 'christmas' ||
                    widget.template.style == 'graduation'
                ? Colors.white
                : const Color(0xFF493653)),
        fontSize: widget.template.style == 'photo' ? 27 : 25,
      ),
    );
    if (widget.template.style == 'photo') {
      elements.add(
        CardElement(
          id: '${widget.template.id}_photo_frame',
          kind: ElementKind.image,
          content: 'Thêm ảnh của hai bạn',
          position: const Offset(.5, .41),
          color: const Color(0xFF806A78),
          fontSize: 15,
        ),
      );
    }
    const points = [
      Offset(.13, .2),
      Offset(.86, .2),
      Offset(.14, .82),
      Offset(.86, .82),
      Offset(.5, .18),
      Offset(.5, .88),
      Offset(.12, .52),
      Offset(.88, .52),
    ];
    for (var i = 0; i < widget.template.decorations.length; i++) {
      elements.add(
        CardElement(
          id: '${widget.template.id}_decoration_$i',
          kind: ElementKind.sticker,
          content: widget.template.decorations[i],
          position: points[i % points.length],
          color: const Color(0xFF493653),
          fontSize: i % 2 == 0 ? 26 : 21,
        ),
      );
    }
  }

  void checkpoint() {
    undoStack.add(elements.map(_copy).toList());
    redoStack.clear();
  }

  CardElement _copy(CardElement e) => CardElement(
    id: e.id,
    kind: e.kind,
    content: e.content,
    position: e.position,
    color: e.color,
    fontSize: e.fontSize,
    imagePath: e.imagePath,
    imageBytes: e.imageBytes,
    width: e.width,
    height: e.height,
  );
  CardElement? get active {
    for (final e in elements) {
      if (e.id == selected) return e;
    }
    return null;
  }

  void add(ElementKind kind, String text) {
    checkpoint();
    final e = CardElement(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: kind,
      content: text,
      position: Offset(.5, .48),
      color: const Color(0xFF493653),
      fontSize: kind == ElementKind.sticker ? 42 : 23,
    );
    setState(() {
      elements.add(e);
      selected = e.id;
    });
  }

  void addImage(PickedCardImage image) {
    checkpoint();
    final element = CardElement(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      kind: ElementKind.image,
      content: image.name,
      imagePath: image.path,
      imageBytes: image.bytes,
      position: const Offset(.5, .5),
      width: 150,
      height: 110,
    );
    setState(() {
      elements.add(element);
      selected = element.id;
    });
  }

  void undo() {
    if (undoStack.isEmpty) return;
    redoStack.add(elements.map(_copy).toList());
    setState(() {
      elements
        ..clear()
        ..addAll(undoStack.removeLast());
      selected = elements.isEmpty ? null : elements.last.id;
    });
  }

  void redo() {
    if (redoStack.isEmpty) return;
    undoStack.add(elements.map(_copy).toList());
    setState(() {
      elements
        ..clear()
        ..addAll(redoStack.removeLast());
      selected = elements.isEmpty ? null : elements.last.id;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.canvas,
    appBar: AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Thiết kế thiệp',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          tooltip: 'Lưu thiết kế',
          onPressed: isSaving ? null : _save,
          icon: const Icon(Icons.save_outlined),
        ),
        IconButton(
          tooltip: 'Hoàn tác',
          onPressed: undoStack.isEmpty ? null : undo,
          icon: const Icon(Icons.undo),
        ),
        IconButton(
          tooltip: 'Làm lại',
          onPressed: redoStack.isEmpty ? null : redo,
          icon: const Icon(Icons.redo),
        ),
        TextButton.icon(
          onPressed: _preview,
          icon: const Icon(Icons.visibility_outlined),
          label: const Text('Xem trước'),
        ),
      ],
    ),
    body: Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final w = (box.maxWidth - 36).clamp(0.0, 520.0);
              final h = w * 1.25;
              return Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: w,
                        height: h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: backgrounds[background],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.plum.withValues(alpha: .13),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: TemplateCanvasDecoration(
                                    template: widget.template,
                                    colors: backgrounds[background],
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: GestureDetector(
                                  onTap: () => setState(() => selected = null),
                                  child: const SizedBox.expand(),
                                ),
                              ),
                              for (final element in elements)
                                _CanvasElement(
                                  key: ValueKey(element.id),
                                  element: element,
                                  selected: selected == element.id,
                                  onTap: () =>
                                      setState(() => selected = element.id),
                                  onDragStart: checkpoint,
                                  onMove: (delta) => setState(
                                    () => element.position = Offset(
                                      (element.position.dx + delta.dx / w)
                                          .clamp(.03, .97),
                                      (element.position.dy + delta.dy / h)
                                          .clamp(.03, .97),
                                    ),
                                  ),
                                  onResizeStart: checkpoint,
                                  onResize: (delta) => setState(() {
                                    final ratio =
                                        element.width / element.height;
                                    final proposed =
                                        (element.width +
                                                delta.dx +
                                                delta.dy * ratio)
                                            .clamp(76.0, w * .82)
                                            .toDouble();
                                    final widthLimitedByHeight =
                                        (h * .72) * ratio;
                                    element.width =
                                        proposed > widthLimitedByHeight
                                        ? widthLimitedByHeight
                                        : proposed;
                                    element.height = element.width / ratio;
                                  }),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 11),
                      const Text(
                        'Chạm để chọn · Kéo để di chuyển',
                        style: TextStyle(color: AppTheme.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        _editorPanel(),
      ],
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 12),
        child: Row(
          children: [
            Expanded(child: _tool(Icons.text_fields, 'Văn bản', _addText)),
            Expanded(
              child: _tool(
                isPickingImage ? Icons.hourglass_top : Icons.image_outlined,
                isPickingImage ? 'Đang chọn' : 'Hình ảnh',
                _imagePicker,
                enabled: !isPickingImage,
              ),
            ),
            Expanded(
              child: _tool(Icons.emoji_emotions_outlined, 'Sticker', _stickers),
            ),
            Expanded(
              child: _tool(Icons.palette_outlined, 'Nền', _backgroundPicker),
            ),
            Expanded(
              child: _tool(
                Icons.delete_outline,
                'Xóa',
                _delete,
                enabled: active != null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _editorPanel() {
    final e = active;
    if (e == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 4),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: e.kind == ElementKind.text
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Chỉnh sửa văn bản',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => selected = null),
                      icon: const Icon(Icons.close, size: 19),
                    ),
                  ],
                ),
                TextFormField(
                  initialValue: e.content,
                  onChanged: (v) => setState(() => e.content = v),
                  decoration: const InputDecoration(
                    hintText: 'Nội dung thiệp',
                    isDense: true,
                  ),
                ),
                Row(
                  children: [
                    const Text(
                      'Cỡ chữ',
                      style: TextStyle(fontSize: 12, color: AppTheme.muted),
                    ),
                    Expanded(
                      child: Slider(
                        value: e.fontSize.clamp(14, 40),
                        min: 14,
                        max: 40,
                        onChanged: (v) => setState(() => e.fontSize = v),
                      ),
                    ),
                    ..._colorDots((c) => setState(() => e.color = c)),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    e.kind == ElementKind.sticker
                        ? 'Sticker đã chọn'
                        : 'Hình ảnh minh họa đã chọn',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                ..._colorDots((c) => setState(() => e.color = c)),
                IconButton(
                  onPressed: _delete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _colorDots(ValueChanged<Color> onPick) => [
    for (final c in [
      const Color(0xFF493653),
      const Color(0xFF7955C8),
      const Color(0xFFE95D8B),
      const Color(0xFF377D6A),
      const Color(0xFFDA8D23),
    ])
      GestureDetector(
        onTap: () => onPick(c),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 21,
          height: 21,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              const BoxShadow(color: Color(0x22000000), blurRadius: 3),
            ],
          ),
        ),
      ),
  ];
  Widget _tool(
    IconData icon,
    String title,
    VoidCallback action, {
    bool enabled = true,
  }) => InkWell(
    onTap: enabled ? action : null,
    borderRadius: BorderRadius.circular(14),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon == Icons.delete_outline)
            Icon(
              icon,
              size: 28,
              color: enabled ? AppTheme.plum : AppTheme.muted,
            )
          else
            PaperIcon(
              icon == Icons.text_fields
                  ? PaperKind.text
                  : icon == Icons.emoji_emotions_outlined
                  ? PaperKind.sticker
                  : icon == Icons.palette_outlined
                  ? PaperKind.palette
                  : PaperKind.photo,
            ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: enabled ? AppTheme.ink : AppTheme.muted,
            ),
          ),
        ],
      ),
    ),
  );
  Future<void> _addText() async {
    final c = TextEditingController(text: 'Viết lời chúc của bạn');
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Thêm văn bản'),
        content: TextField(
          controller: c,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Nhập nội dung'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Thêm'),
          ),
        ],
      ),
    );
    if (text != null && text.isNotEmpty) add(ElementKind.text, text);
  }

  void _stickers() => showStickerPicker(
    context,
    (sticker) => add(ElementKind.sticker, sticker.glyph),
  );
  void _imagePicker() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Thêm hình ảnh'),
              subtitle: Text('Chọn ảnh có sẵn hoặc chụp ảnh mới.'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn từ thư viện'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(fromCamera: false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Chụp ảnh bằng camera'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(fromCamera: true);
              },
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    setState(() => isPickingImage = true);
    try {
      final image = fromCamera
          ? await imagePickerService.captureWithCamera()
          : await imagePickerService.pickFromGallery();
      if (image != null && mounted) addImage(image);
    } catch (error) {
      if (mounted) _toast('Không thể chọn ảnh: $error');
    } finally {
      if (mounted) setState(() => isPickingImage = false);
    }
  }

  void _backgroundPicker() => showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chọn nền thiệp',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            children: List.generate(
              backgrounds.length,
              (i) => GestureDetector(
                onTap: () {
                  setState(() => background = i);
                  Navigator.pop(ctx);
                },
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: backgrounds[i]),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: background == i
                          ? AppTheme.plum
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  void _delete() {
    if (active == null) return;
    checkpoint();
    setState(() {
      elements.removeWhere((e) => e.id == selected);
      selected = null;
    });
  }

  Future<void> _preview() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CardPreviewScreen(
          template: widget.template,
          elements: elements,
          colors: backgrounds[background],
          onSave: _save,
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (isSaving) return;
    setState(() => isSaving = true);
    final c = TextEditingController(
      text: widget.initialCard?.title ?? widget.template.name,
    );
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lưu bản nháp'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 110,
              width: 140,
              child: TemplateArt(template: widget.template, compact: true),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: c,
              decoration: const InputDecoration(labelText: 'Tên thiệp'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (name == null || name.trim().isEmpty) {
      setState(() => isSaving = false);
      return;
    }
    try {
      final now = DateTime.now();
      if (widget.onPersist != null) {
        final model = CardModel(
          id: cardId ?? '',
          userId: '',
          title: name,
          template: widget.template,
          backgroundColors: List<Color>.of(backgrounds[background]),
          elements: elements.map(_copy).toList(),
          createdAt: widget.initialCard?.createdAt ?? now,
          updatedAt: now,
        );
        cardId = await widget.onPersist!(model);
      } else {
        widget.onSave(name);
      }
      if (mounted) {
        _toast('✓ Đã lưu vào Thiệp của tôi');
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        final message = error.toString().replaceFirst(
          'CardServiceException: ',
          '',
        );
        _toast(
          message.isEmpty ? 'Không thể lưu thiệp. Vui lòng thử lại.' : message,
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  void _toast(String text) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), behavior: SnackBarBehavior.floating),
  );
}

class _CanvasElement extends StatelessWidget {
  const _CanvasElement({
    super.key,
    required this.element,
    required this.selected,
    required this.onTap,
    required this.onDragStart,
    required this.onMove,
    required this.onResizeStart,
    required this.onResize,
  });
  final CardElement element;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDragStart;
  final ValueChanged<Offset> onMove;
  final VoidCallback onResizeStart;
  final ValueChanged<Offset> onResize;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment(
      element.position.dx * 2 - 1,
      element.position.dy * 2 - 1,
    ),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          onPanStart: (_) {
            onTap();
            onDragStart();
          },
          onPanUpdate: (d) => onMove(d.delta),
          child: Container(
            padding: element.kind == ElementKind.image
                ? EdgeInsets.zero
                : const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
            decoration: BoxDecoration(
              border: selected
                  ? Border.all(color: AppTheme.plum, width: 1.5)
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: element.kind == ElementKind.image
                ? _imageContent()
                : element.kind == ElementKind.text
                ? Text(
                    element.content,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: element.color,
                      fontSize: element.fontSize,
                      fontWeight: FontWeight.w700,
                      height: 1.12,
                    ),
                  )
                : Text(
                    element.content,
                    style: TextStyle(
                      fontSize: element.fontSize,
                      color: element.color,
                    ),
                  ),
          ),
        ),
        if (selected && element.kind == ElementKind.image)
          Positioned(
            right: -9,
            bottom: -9,
            child: GestureDetector(
              onPanStart: (_) => onResizeStart(),
              onPanUpdate: (details) => onResize(details.delta),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: AppTheme.plum,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0x33000000), blurRadius: 4),
                  ],
                ),
                child: const Icon(
                  Icons.open_in_full,
                  color: Colors.white,
                  size: 13,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _imageContent() => Container(
    width: element.width,
    height: element.height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: const Color(0xFFFFFCF5),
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
    child: element.imageBytes != null
        ? Image.memory(
            element.imageBytes!,
            fit: BoxFit.cover,
            width: element.width,
            height: element.height,
            errorBuilder: (_, error, stack) => _imagePlaceholder(),
          )
        : _imagePlaceholder(),
  );

  Widget _imagePlaceholder() => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFF5C7CE), Color(0xFFDBCDF2), Color(0xFFB8D9D0)],
      ),
    ),
    child: Center(
      child: element.content.isEmpty
          ? const Icon(Icons.add_a_photo_outlined, color: Colors.white)
          : Text(
              element.content,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: element.color,
                fontSize: element.fontSize < 18 ? element.fontSize : 14,
                fontWeight: FontWeight.w600,
              ),
            ),
    ),
  );
}
