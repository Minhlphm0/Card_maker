import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/card_service.dart';
import 'screens/auth_screens.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CardMakerApp());
}

class CardMakerApp extends StatelessWidget {
  const CardMakerApp({super.key, this.authService, this.cardRepository});

  final AuthService? authService;
  final CardRepository? cardRepository;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'CardMaker',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    themeMode: ThemeMode.light,
    home: AuthGate(authService: authService, cardRepository: cardRepository),
  );
}
