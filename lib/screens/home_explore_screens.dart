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
    this.onCategory,
    required this.onTemplate,
    required this.onCreate,
  });
  final CardMakerUser user;
  final VoidCallback onExplore;
  final ValueChanged<String>? onCategory;
  final ValueChanged<CardTemplate> onTemplate;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 104),
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTheme.plum,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                color: Colors.white,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tạo thiệp vui nhé, ${user.name.split(' ').first}!',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Chọn mẫu thiệp bạn muốn gửi hôm nay',
                    style: TextStyle(color: AppTheme.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _message(context, 'Chưa hỗ trợ thông báo đẩy.'),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _sectionHeading('Thư viện thiệp', action: 'Tất cả', onTap: onExplore),
        const SizedBox(height: 10),
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final category in templateCategories)
                Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ActionChip(
                    label: Text(category),
                    onPressed: category == 'Tất cả'
                        ? onExplore
                        : () => onCategory?.call(category),
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    labelStyle: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.ink,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Mẫu nổi bật',
                    style: TextStyle(
                      color: AppTheme.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: onExplore,
                    child: const Text('Xem tất cả'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 120,
                child: GestureDetector(
                  onTap: () => onTemplate(templates.first),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: TemplateArt(template: templates.first),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 27),
        _sectionHeading(
          'Khám phá mẫu thiệp',
          action: 'Xem tất cả',
          onTap: onExplore,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 172,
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

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.onTemplate,
    this.initialCategory = 'Tất cả',
  });
  final String initialCategory;
  final ValueChanged<CardTemplate> onTemplate;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late String category = widget.initialCategory;
  String query = '';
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
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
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
