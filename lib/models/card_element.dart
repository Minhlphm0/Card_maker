import 'dart:typed_data';

import 'package:flutter/material.dart';

enum ElementKind { text, sticker, image }

class StickerItem {
  const StickerItem({
    required this.glyph,
    required this.category,
    this.label = '',
  });
  final String glyph;
  final String category;
  final String label;
}

class CardElement {
  CardElement({
    required this.id,
    required this.kind,
    required this.content,
    required this.position,
    this.color = const Color(0xFF34264D),
    this.fontSize = 24,
    this.imagePath,
    this.imageBytes,
    this.width = 150,
    this.height = 92,
  });
  final String id;
  final ElementKind kind;
  String content;
  Offset position;
  Color color;
  double fontSize;
  String? imagePath;
  Uint8List? imageBytes;
  double width;
  double height;
}
