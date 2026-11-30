import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/card_template.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import '../widgets/template_art.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.user,
    required this.onExplore,
    required this.onTemplate,
    required this.onCreate,
  });
  final CardMakerUser user;
  final VoidCallback onExplore;
  final ValueChanged<CardTemplate> onTemplate;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFE9DFFF),
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'M',
                style: const TextStyle(
                  color: AppTheme.plum,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Xin chào, ${user.name} 👋',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Hôm nay bạn muốn gửi điều gì?',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _message(context, 'Bạn đã cập nhật!'),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          readOnly: true,
          onTap: onExplore,
          decoration: const InputDecoration(
            hintText: 'Tìm kiếm mẫu thiệp...',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 25),
        _sectionHeading('Danh mục', action: 'Xem tất cả', onTap: onExplore),
        const SizedBox(height: 14),
        SizedBox(
          height: 86,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              _CategoryChip('🎂', 'Sinh nhật'),
              _CategoryChip('💗', 'Tình yêu'),
              _CategoryChip('🎉', 'Chúc mừng'),
              _CategoryChip('🙏', 'Cảm ơn'),
              _CategoryChip('🎄', 'Giáng sinh'),
              _CategoryChip('🎈', 'Lễ hội'),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Container(
          height: 168,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF7751C5), Color(0xFFB38CE6)],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Món quà nhỏ\ntừ trái tim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.tonal(
                      onPressed: onCreate,
                      child: const Text('Tạo ngay'),
                    ),
                  ],
                ),
              ),
              const Text('💌', style: TextStyle(fontSize: 72)),
            ],
          ),
        ),
        const SizedBox(height: 27),
        _sectionHeading(
          'Mẫu thiệp nổi bật',
          action: 'Xem tất cả',
          onTap: onExplore,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 5,
            separatorBuilder: (_, i) => const SizedBox(width: 13),
            itemBuilder: (context, i) => SizedBox(
              width: 155,
              child: _TemplateCard(
                template: templates[i],
                onTap: () => onTemplate(templates[i]),
                compact: true,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _sectionHeading(String title, {String? action, VoidCallback? onTap}) =>
    Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.ink,
            ),
          ),
        ),
        if (action != null) TextButton(onPressed: onTap, child: Text(action)),
      ],
    );

class _CategoryChip extends StatelessWidget {
  const _CategoryChip(this.emoji, this.title);
  final String emoji, title;
  @override
  Widget build(BuildContext context) => Container(
    width: 72,
    margin: const EdgeInsets.only(right: 12),
    child: Column(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, color: AppTheme.muted),
        ),
      ],
    ),
  );
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onTemplate});
  final ValueChanged<CardTemplate> onTemplate;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String category = 'Tất cả', query = '';
  @override
  Widget build(BuildContext context) {
    final items = templates
        .where(
          (template) =>
              (category == 'Tất cả' || template.category == category) &&
              (query.isEmpty ||
                  template.name.toLowerCase().contains(query.toLowerCase()) ||
                  template.headline.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  template.category.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  template.tags.any(
                    (tag) => tag.toLowerCase().contains(query.toLowerCase()),
                  )),
        )
        .toList();
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Khám phá mẫu thiệp',
                  style: TextStyle(fontSize: 27, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Chọn một thiết kế và bắt đầu sáng tạo',
                  style: TextStyle(color: AppTheme.muted),
                ),
                const SizedBox(height: 16),
                TextField(
                  onChanged: (value) => setState(() => query = value),
                  decoration: const InputDecoration(
                    hintText: 'Tìm mẫu thiệp...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: templateCategories
                        .map(
                          (value) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              avatar: categoryEmoji[value] == null
                                  ? null
                                  : Text(
                                      categoryEmoji[value]!,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                              label: Text(value),
                              selected: category == value,
                              onSelected: (_) =>
                                  setState(() => category = value),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
              itemCount: items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: .68,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) => TweenAnimationBuilder<double>(
                tween: Tween(begin: .92, end: 1),
                duration: Duration(milliseconds: 220 + (index % 6) * 45),
                curve: Curves.easeOutCubic,
                builder: (context, scale, child) => Opacity(
                  opacity: ((scale - .92) / .08).clamp(0.0, 1.0).toDouble(),
                  child: Transform.scale(scale: scale, child: child),
                ),
                child: _TemplateCard(
                  template: items[index],
                  onTap: () =>
                      _showDetail(context, items[index], widget.onTemplate),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.onTap,
    this.compact = false,
  });
  final CardTemplate template;
  final VoidCallback onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (compact)
              Expanded(child: TemplateArt(template: template, compact: true))
            else
              AspectRatio(
                aspectRatio: .88,
                child: TemplateArt(template: template, compact: true),
              ),
            const SizedBox(height: 7),
            Text(
              template.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  '${categoryEmoji[template.category] ?? '✦'} ${template.category}',
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    template.tags.take(2).join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppTheme.plum, fontSize: 9),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void _showDetail(
  BuildContext context,
  CardTemplate template,
  ValueChanged<CardTemplate> use,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 250,
            width: double.infinity,
            child: TemplateArt(template: template),
          ),
          const SizedBox(height: 20),
          Text(
            template.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(template.category, style: const TextStyle(color: AppTheme.plum)),
          const SizedBox(height: 10),
          Text(
            template.description,
            style: const TextStyle(color: AppTheme.muted, height: 1.5),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 4,
            children: template.tags
                .map(
                  (tag) => Chip(
                    label: Text(tag),
                    visualDensity: VisualDensity.compact,
                    backgroundColor: const Color(0xFFF1ECFA),
                    side: BorderSide.none,
                    labelStyle: const TextStyle(
                      color: AppTheme.plum,
                      fontSize: 11,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(sheetContext);
                use(template);
              },
              child: const Text('Sử dụng mẫu này'),
            ),
          ),
        ],
      ),
    ),
  );
}

void _message(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
