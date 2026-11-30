import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/models/card_element.dart';
import 'package:my_app/models/card_model.dart';
import 'package:my_app/models/card_template.dart';

void main() {
  test('Firestore map round-trip restores editor state and image bytes', () {
    final createdAt = DateTime.utc(2026, 11, 12, 10);
    final card = CardModel(
      id: 'card-1',
      userId: 'user-1',
      title: 'A personal card',
      template: blankCardTemplate,
      backgroundColors: const [Color(0xFFFFE0EA), Color(0xFFFFF2DB)],
      elements: [
        CardElement(
          id: 'text-1',
          kind: ElementKind.text,
          content: 'Hello!',
          position: const Offset(.25, .7),
          color: const Color(0xFF7955C8),
          fontSize: 31,
          width: 190,
          height: 80,
        ),
        CardElement(
          id: 'image-1',
          kind: ElementKind.image,
          content: 'photo.jpg',
          position: const Offset(.6, .4),
          imagePath: '/local/photo.jpg',
          imageBytes: Uint8List.fromList([1, 2, 3, 255]),
          width: 120,
          height: 90,
        ),
      ],
      createdAt: createdAt,
      updatedAt: createdAt,
    );

    final restored = CardModel.fromFirestore(card.id, card.toFirestore());
    expect(restored.userId, card.userId);
    expect(restored.title, card.title);
    expect(restored.template.id, 'blank');
    expect(restored.backgroundColors, card.backgroundColors);
    expect(restored.elements, hasLength(2));
    expect(restored.elements.first.position, const Offset(.25, .7));
    expect(restored.elements.first.color, const Color(0xFF7955C8));
    expect(restored.elements.first.fontSize, 31);
    expect(restored.elements.last.imagePath, '/local/photo.jpg');
    expect(
      restored.elements.last.imageBytes,
      Uint8List.fromList([1, 2, 3, 255]),
    );
    expect(restored.elements.last.width, 120);
    expect(restored.createdAt.isAtSameMomentAs(createdAt), isTrue);
  });
}
