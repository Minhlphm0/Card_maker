# CardMaker

Flutter UI prototype for creating and sharing greeting cards. The app uses local mock data only; it does not require a backend or external service.

## Run

```bash
flutter pub get
flutter run
```

For Android, install Android Studio and the Android SDK, then connect an Android device or start an emulator. You can also run the web version with `flutter run -d chrome`.

## Main flows

- Splash, onboarding, sign in, and sign up.
- Home, template discovery and details, saved cards, and profile/settings.
- Card editor with draggable text and stickers, mock image insertion, background colors, undo/redo, preview, and local draft saving.

## Source layout

- `lib/screens/`: authentication, navigation, home/explore, editor, saved cards, profile, and settings.
- `lib/widgets/`: reusable card artwork.
- `lib/models/`: card templates, card elements, saved cards, and user.
- `lib/data/`: template and category mock data.
- `lib/theme/`: app colors and Material 3 theme.
