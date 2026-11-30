import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';
import 'package:my_app/data/mock_data.dart';
import 'package:my_app/models/user.dart';
import 'package:my_app/models/card_model.dart';
import 'package:my_app/models/card_template.dart';
import 'package:my_app/screens/card_editor_screen.dart';
import 'package:my_app/screens/main_shell.dart';
import 'package:my_app/screens/profile_screens.dart';
import 'package:my_app/screens/auth_screens.dart';
import 'package:my_app/services/auth_service.dart';
import 'package:my_app/services/card_service.dart';

void main() {
  testWidgets('save opens one dialog and cancellation releases save lock', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CardEditorScreen(template: blankCardTemplate, onSave: (_) {}),
      ),
    );
    final save = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Lưu thiết kế',
    );
    final callback = tester.widget<IconButton>(save).onPressed!;
    callback();
    callback();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(save).onPressed, isNotNull);
  });
  testWidgets('Google blocks repeated taps and cancellation allows retry', (
    tester,
  ) async {
    final auth = _FakeAuthService();
    auth.googlePending = Completer<void>();
    await tester.pumpWidget(MaterialApp(home: LoginScreen(authService: auth)));
    final button = find.widgetWithText(OutlinedButton, 'Tiếp tục với Google');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    await tester.tap(button);
    expect(auth.googleCalls, 1);
    auth.googlePending!.complete();
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
    auth.googlePending = Completer<void>();
    await tester.tap(button);
    auth.googlePending!.completeError(
      const AuthServiceException('Google: test failure'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Google: test failure'), findsOneWidget);
    expect(tester.widget<OutlinedButton>(button).onPressed, isNotNull);
  });
  testWidgets('home category filters explore and view all resets it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: MainShell(
          user: CardMakerUser(
            uid: 'test-user',
            name: 'Test',
            email: 'test@example.com',
          ),
          authService: _FakeAuthService(),
          cardRepository: _FakeCardRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final category in templateCategories.skip(1)) {
      await tester.ensureVisible(find.text(category).first);
      await tester.tap(find.text(category).first);
      await tester.pumpAndSettle();
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, category),
      );
      expect(chip.selected, isTrue);
      await tester.tap(find.text('Trang chủ').last);
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(find.text('Xem tất cả').first);
    await tester.tap(find.text('Xem tất cả').first);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Tất cả'))
          .selected,
      isTrue,
    );
  });

  testWidgets('settings has no dark mode or fake notification toggle', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Chế độ tối'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Chưa hỗ trợ thông báo đẩy'), findsOneWidget);
  });
  testWidgets('splash, onboarding, sign-in and main navigation work', (
    tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      CardMakerApp(
        authService: authService,
        cardRepository: _FakeCardRepository(),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Thiết kế thiệp dễ dàng'), findsOneWidget);

    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại!'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'nguyen@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secure123');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo thiệp vui nhé, Nguyễn!'), findsOneWidget);

    await tester.tap(find.text('Khám phá').last);
    await tester.pumpAndSettle();
    expect(find.text('Khám phá'), findsWidgets);
    expect(find.text('Nến mật ong'), findsWidgets);
  });

  testWidgets('invalid credentials do not open the authenticated home', (
    tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      CardMakerApp(
        authService: authService,
        cardRepository: _FakeCardRepository(),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'nguyen@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-pass');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.text('Email hoặc mật khẩu không đúng.'), findsOneWidget);
    expect(find.text('Khám phá'), findsNothing);
  });

  testWidgets('registration requires valid and matching passwords', (
    tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      CardMakerApp(
        authService: authService,
        cardRepository: _FakeCardRepository(),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Đăng ký'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.ensureVisible(fields.at(0));
    await tester.enterText(fields.at(0), 'An Nguyen');
    await tester.ensureVisible(fields.at(1));
    await tester.enterText(fields.at(1), 'an@example.com');
    await tester.ensureVisible(fields.at(2));
    await tester.enterText(fields.at(2), 'secure123');
    await tester.ensureVisible(fields.at(3));
    await tester.enterText(fields.at(3), 'different123');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    expect(find.text('Mật khẩu chưa khớp'), findsOneWidget);
    expect(find.text('Khám phá'), findsNothing);

    await tester.ensureVisible(fields.at(3));
    await tester.enterText(fields.at(3), 'secure123');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo thiệp vui nhé, An!'), findsOneWidget);
  });

  test('template and sticker libraries have expected coverage', () {
    expect(templates, hasLength(20));
    expect(stickers, hasLength(59));
    expect(
      templates.map((template) => template.category).toSet(),
      containsAll([
        'Sinh nhật',
        'Tình yêu',
        'Cảm ơn',
        'Giáng sinh',
        'Chúc mừng',
      ]),
    );
    expect(
      stickers.map((sticker) => sticker.category).toSet(),
      containsAll([
        'Love',
        'Birthday',
        'Decoration',
        'Floral',
        'Christmas',
        'Shapes',
        'Frames',
        'Decorative',
      ]),
    );
  });

  testWidgets('editor opens the categorized sticker picker and preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CardEditorScreen(template: templates.first, onSave: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thêm một tuổi'), findsOneWidget);

    await tester.tap(find.text('Sticker'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn Sticker'), findsOneWidget);
    await tester.drag(find.byType(ChoiceChip).first, const Offset(-520, 0));
    await tester.pumpAndSettle();
    expect(find.text('Christmas'), findsOneWidget);
    await tester.tap(find.text('Christmas'));
    await tester.pumpAndSettle();
    expect(find.text('🎅'), findsOneWidget);
    await tester.tap(find.text('🎅'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Xem trước'));
    await tester.pumpAndSettle();
    expect(find.text('Xem trước'), findsOneWidget);
    expect(find.text('🎅'), findsOneWidget);
  });

  testWidgets('blank card editor starts without template text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CardEditorScreen(template: blankCardTemplate, onSave: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Thêm một tuổi'), findsNothing);
    expect(find.text('Thiệp trống'), findsNothing);
  });
}

class _FakeAuthService implements AuthService {
  @override
  Future<void> setRememberSignIn(bool remember) async {}
  Completer<void>? googlePending;
  int googleCalls = 0;
  @override
  Future<void> resetPassword(String email) async {}
  @override
  Future<void> signInGoogle() async {
    googleCalls++;
    await googlePending?.future;
  }

  final _changes = StreamController<CardMakerUser?>.broadcast();
  CardMakerUser? _user;

  @override
  CardMakerUser? getCurrentUser() => _user;

  @override
  Stream<CardMakerUser?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  @override
  Future<CardMakerUser> signIn({
    required String email,
    required String password,
  }) async {
    if (password != 'secure123') {
      throw const AuthServiceException('Email hoặc mật khẩu không đúng.');
    }
    _user = CardMakerUser(
      uid: 'test-user',
      name: 'Nguyễn An',
      email: email.trim(),
    );
    _changes.add(_user);
    return _user!;
  }

  @override
  Future<CardMakerUser> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _user = CardMakerUser(
      uid: 'test-user',
      name: fullName.trim(),
      email: email.trim(),
    );
    _changes.add(_user);
    return _user!;
  }

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }

  @override
  Future<CardMakerUser> updateDisplayName(String fullName) async {
    final current = _user;
    if (current == null) {
      throw const AuthServiceException('Phiên đăng nhập đã kết thúc.');
    }
    _user = CardMakerUser(
      uid: current.uid,
      name: fullName.trim(),
      email: current.email,
    );
    _changes.add(_user);
    return _user!;
  }
}

class _FakeCardRepository implements CardRepository {
  @override
  Stream<List<CardModel>> getUserCards() => Stream.value(const []);

  @override
  Future<String> createCard(CardModel card) async => 'test-card';

  @override
  Future<void> updateCard(CardModel card) async {}

  @override
  Future<void> deleteCard(String id) async {}
}
