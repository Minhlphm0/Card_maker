import 'package:flutter/material.dart';

class CardTemplate {
  const CardTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.emoji,
    required this.colors,
    required this.description,
    this.tags = const [],
    this.headline = '',
    this.style = 'editorial',
    this.decorations = const [],
  });
  final String id, name, category, emoji, description;
  final List<Color> colors;
  final List<String> tags;
  final String headline;
  final String style;
  final List<String> decorations;
}

const blankCardTemplate = CardTemplate(
  id: 'blank',
  name: 'Thiệp trống',
  category: 'Tự thiết kế',
  emoji: '',
  colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
  description: 'Thiệp trắng để bạn tự thiết kế.',
  headline: '',
  style: 'blank',
);

class SavedCard {
  SavedCard({
    required this.id,
    required this.name,
    required this.template,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  final String id;
  String name;
  final CardTemplate template;
  final DateTime createdAt;
}
