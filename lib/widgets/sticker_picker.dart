import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/card_element.dart';
import '../theme/app_theme.dart';

Future<void> showStickerPicker(
  BuildContext context,
  ValueChanged<StickerItem> onSelected,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  backgroundColor: const Color(0xFFFCFBFE),
  builder: (sheetContext) => _StickerPicker(
    onSelected: (sticker) {
      Navigator.pop(sheetContext);
      onSelected(sticker);
    },
  ),
);

class _StickerPicker extends StatefulWidget {
  const _StickerPicker({required this.onSelected});
  final ValueChanged<StickerItem> onSelected;
  @override
  State<_StickerPicker> createState() => _StickerPickerState();
}

class _StickerPickerState extends State<_StickerPicker> {
  String category = 'Tất cả';
  @override
  Widget build(BuildContext context) {
    final filtered = stickers
        .where(
          (sticker) => category == 'Tất cả' || sticker.category == category,
        )
        .toList();
    final height = MediaQuery.sizeOf(context).height * .72;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chọn Sticker',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${filtered.length} mẫu trang trí',
              style: const TextStyle(color: AppTheme.muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 39,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: stickerCategories.map((value) {
                  final icon = stickerCategoryEmoji[value];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: icon == null
                          ? null
                          : Text(icon, style: const TextStyle(fontSize: 13)),
                      label: Text(value),
                      selected: category == value,
                      onSelected: (_) => setState(() => category = value),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = (constraints.maxWidth / 64).floor().clamp(
                    5,
                    6,
                  );
                  return GridView.builder(
                    key: PageStorageKey(category),
                    itemCount: filtered.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisExtent: 78,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemBuilder: (context, index) => _StickerTile(
                      item: filtered[index],
                      onTap: () => widget.onSelected(filtered[index]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StickerTile extends StatefulWidget {
  const _StickerTile({required this.item, required this.onTap});
  final StickerItem item;
  final VoidCallback onTap;
  @override
  State<_StickerTile> createState() => _StickerTileState();
}

class _StickerTileState extends State<_StickerTile> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => pressed = true),
    onExit: (_) => setState(() => pressed = false),
    child: GestureDetector(
      onTapDown: (_) => setState(() => pressed = true),
      onTapCancel: () => setState(() => pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: pressed ? .9 : 1,
        duration: const Duration(milliseconds: 120),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: pressed ? const Color(0xFFECE5FC) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: pressed
                  ? AppTheme.plum.withValues(alpha: .35)
                  : const Color(0xFFEDEAF2),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF39235E)
                    .withValues(alpha: pressed ? .1 : .035),
                blurRadius: pressed ? 9 : 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Tooltip(
            message: widget.item.label,
            child: Center(
              child: Text(
                widget.item.glyph,
                style: TextStyle(
                  fontSize: widget.item.glyph.length > 1 ? 28 : 30,
                  color: const Color(0xFF493653),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
