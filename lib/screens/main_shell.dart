import 'package:flutter/material.dart';

import '../models/card_template.dart';
import '../widgets/paper_icon.dart';
import '../models/card_model.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/card_service.dart';
import 'home_explore_screens.dart';
import 'my_cards_screen.dart';
import 'profile_screens.dart';
import 'card_editor_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.user,
    required this.authService,
    this.cardRepository,
  });

  final CardMakerUser user;
  final AuthService authService;
  final CardRepository? cardRepository;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  int tab = 0;
  String exploreCategory = 'Tất cả';
  int exploreRevision = 0;
  void openCategory(String category) => setState(() {
    exploreCategory = category;
    exploreRevision++;
    tab = 1;
  });
  int cardsRetryToken = 0;
  late CardRepository cardService;
  late Stream<List<CardModel>> cardsStream;
  late CardMakerUser user;
  @override
  void initState() {
    super.initState();
    user = widget.user;
    cardService = widget.cardRepository ?? CardService();
    cardsStream = cardService.getUserCards();
  }

  @override
  void didUpdateWidget(covariant MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      user = widget.user;
      cardsStream = cardService.getUserCards();
    }
    if (oldWidget.cardRepository != widget.cardRepository &&
        widget.cardRepository != null) {
      cardService = widget.cardRepository!;
      cardsStream = cardService.getUserCards();
    }
  }

  void chooseTab(int value) => setState(() => tab = value);
  void openBlankEditor() => openEditor(blankCardTemplate);

  void openEditor(CardTemplate template, {CardModel? savedCard}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CardEditorScreen(
          template: savedCard?.template ?? template,
          initialCard: savedCard,
          onSave: (_) {},
          onPersist: (card) async => card.id.isEmpty
              ? cardService.createCard(card)
              : _updateCard(card),
        ),
      ),
    );
  }

  Future<String> _updateCard(CardModel card) async {
    await cardService.updateCard(card);
    return card.id;
  }

  Future<void> _deleteCard(CardModel card) async {
    try {
      await cardService.deleteCard(card.id);
    } catch (_) {
      if (mounted) _showMessage('Không thể xóa thiệp. Vui lòng thử lại.');
    }
  }

  Future<void> _renameCard(CardModel card, String title) async {
    await cardService.updateCard(card.copyWith(title: title));
  }

  void _retryCards() => setState(() {
    cardsRetryToken++;
    cardsStream = cardService.getUserCards();
  });

  Future<void> _copyCard(CardModel card) async {
    final now = DateTime.now();
    try {
      await cardService.createCard(
        CardModel(
          id: '',
          userId: user.uid,
          title: '${card.title} (bản sao)',
          template: card.template,
          backgroundColors: List.of(card.backgroundColors),
          elements: card.elements,
          createdAt: now,
          updatedAt: now,
        ),
      );
      if (mounted) _showMessage('Đã sao chép thiệp.');
    } catch (_) {
      if (mounted) _showMessage('Không thể sao chép thiệp. Vui lòng thử lại.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        user: user,
        onExplore: () => openCategory('Tất cả'),
        onCategory: openCategory,
        onTemplate: (template) => openEditor(template),
        onCreate: openBlankEditor,
      ),
      ExploreScreen(
        key: ValueKey(exploreRevision),
        initialCategory: exploreCategory,
        onTemplate: (template) => openEditor(template),
      ),
      MyCardsScreen(
        cards: cardsStream,
        onCreate: openBlankEditor,
        onEdit: (card) => openEditor(card.template, savedCard: card),
        onDelete: _deleteCard,
        onCopy: _copyCard,
        onRename: _renameCard,
        onRetry: _retryCards,
        retryToken: cardsRetryToken,
      ),
      ProfileScreen(
        user: user,
        onCards: () => chooseTab(2),
        onEdit: _updateDisplayName,
        onLogout: _logout,
      ),
    ];
    return Scaffold(
      body: IndexedStack(index: tab, children: pages),
      floatingActionButton: tab < 2
          ? FloatingActionButton.extended(
              onPressed: openBlankEditor,
              icon: const Icon(Icons.add),
              label: const Text('Tạo thiệp'),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFECE9FF),
        selectedIndex: tab,
        onDestinationSelected: chooseTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: PaperIcon(PaperKind.templates),
            selectedIcon: Icon(Icons.explore),
            label: 'Khám phá',
          ),
          NavigationDestination(
            icon: PaperIcon(PaperKind.envelope),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Thiệp của tôi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Hồ sơ',
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      try {
        await widget.authService.signOut();
      } on AuthServiceException catch (error) {
        if (mounted) _showMessage(error.message);
      } catch (_) {
        if (mounted) _showMessage('Không thể đăng xuất. Vui lòng thử lại.');
      }
    }
  }

  Future<CardMakerUser> _updateDisplayName(String name) async {
    try {
      final updatedUser = await widget.authService.updateDisplayName(name);
      if (mounted) setState(() => user = updatedUser);
      return updatedUser;
    } on AuthServiceException {
      rethrow;
    } catch (_) {
      throw const AuthServiceException(
        'Không thể cập nhật hồ sơ. Vui lòng thử lại.',
      );
    }
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}
