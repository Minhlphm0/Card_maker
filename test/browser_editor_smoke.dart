// Manual browser harness: real editor/export, no Firebase and no persistence.
// flutter run -d chrome -t test/browser_editor_smoke.dart --web-port 5354
import 'package:flutter/material.dart';
import 'package:my_app/data/mock_data.dart';
import 'package:my_app/screens/card_editor_screen.dart';

void main() => runApp(
  MaterialApp(
    home: CardEditorScreen(
      template: templates.first,
      onSave: (_) {
        throw StateError('Smoke harness does not save cards to Firebase.');
      },
    ),
  ),
);
