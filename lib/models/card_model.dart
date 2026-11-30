import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'card_element.dart';
import 'card_template.dart';

/// Firestore-ready representation of a complete editable card.
class CardModel {
  const CardModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.template,
    required this.backgroundColors,
    required this.elements,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final CardTemplate template;
  final List<Color> backgroundColors;
  final List<CardElement> elements;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get templateId => template.id;

  CardModel copyWith({String? id, String? title}) => CardModel(
    id: id ?? this.id,
    userId: userId,
    title: title ?? this.title,
    template: template,
    backgroundColors: backgroundColors,
    elements: elements,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'title': title,
    'templateId': template.id,
    'templateConfig': _templateToMap(template),
    'backgroundConfig': {'colors': backgroundColors.map(_colorToHex).toList()},
    'elements': elements.map(_elementToMap).toList(),
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  factory CardModel.fromFirestore(String id, Map<String, dynamic> data) {
    final template = _templateFromMap(
      Map<String, dynamic>.from(data['templateConfig'] as Map),
    );
    final background = Map<String, dynamic>.from(
      data['backgroundConfig'] as Map,
    );
    return CardModel(
      id: id,
      userId: data['userId'] as String,
      title: data['title'] as String? ?? template.name,
      template: template,
      backgroundColors: (background['colors'] as List<dynamic>)
          .map((value) => _colorFromHex(value as String))
          .toList(),
      elements: (data['elements'] as List<dynamic>)
          .map(
            (item) => _elementFromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      createdAt: _date(data['createdAt'], field: 'createdAt'),
      updatedAt: _date(data['updatedAt'], field: 'updatedAt'),
    );
  }

  static Map<String, dynamic> _templateToMap(CardTemplate template) => {
    'id': template.id,
    'name': template.name,
    'category': template.category,
    'emoji': template.emoji,
    'colors': template.colors.map(_colorToHex).toList(),
    'description': template.description,
    'tags': template.tags,
    'headline': template.headline,
    'style': template.style,
    'decorations': template.decorations,
  };

  static CardTemplate _templateFromMap(Map<String, dynamic> map) =>
      CardTemplate(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String? ?? '',
        emoji: map['emoji'] as String? ?? '',
        colors: (map['colors'] as List<dynamic>)
            .map((value) => _colorFromHex(value as String))
            .toList(),
        description: map['description'] as String? ?? '',
        tags: (map['tags'] as List<dynamic>? ?? const []).cast<String>(),
        headline: map['headline'] as String? ?? '',
        style: map['style'] as String? ?? 'editorial',
        decorations: (map['decorations'] as List<dynamic>? ?? const [])
            .cast<String>(),
      );

  static Map<String, dynamic> _elementToMap(CardElement element) => {
    'id': element.id,
    'type': element.kind.name,
    'content': element.content,
    'x': element.position.dx,
    'y': element.position.dy,
    'width': element.width,
    'height': element.height,
    'rotation': 0.0,
    'color': _colorToHex(element.color),
    'fontSize': element.fontSize,
    // No Firebase Storage is used in this step. Inline bytes are bounded by
    // Firestore's document-size validation in CardService.
    'imageBytes': element.imageBytes == null
        ? null
        : base64Encode(element.imageBytes!),
    'imagePath': element.imagePath,
  };

  static CardElement _elementFromMap(Map<String, dynamic> map) => CardElement(
    id: map['id'] as String,
    kind: ElementKind.values.firstWhere(
      (kind) => kind.name == map['type'],
      orElse: () => ElementKind.text,
    ),
    content: map['content'] as String? ?? '',
    position: Offset(
      (map['x'] as num).toDouble(),
      (map['y'] as num).toDouble(),
    ),
    width: (map['width'] as num?)?.toDouble() ?? 150,
    height: (map['height'] as num?)?.toDouble() ?? 92,
    color: _colorFromHex(map['color'] as String? ?? '#FF34264D'),
    fontSize: (map['fontSize'] as num?)?.toDouble() ?? 24,
    imagePath: map['imagePath'] as String?,
    imageBytes: map['imageBytes'] == null
        ? null
        : Uint8List.fromList(base64Decode(map['imageBytes'] as String)),
  );

  static String _colorToHex(Color color) =>
      '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

  static Color _colorFromHex(String value) =>
      Color(int.parse(value.replaceFirst('#', ''), radix: 16));

  static DateTime _date(dynamic value, {required String field}) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    throw FormatException(
      'Firestore field "$field" must be a Timestamp; received ${value.runtimeType}.',
    );
  }
}
