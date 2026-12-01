import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:page_transition/page_transition.dart';
import 'package:toastification/toastification.dart';

import 'screens/home.dart';
import 'screens/library.dart';
import 'screens/search.dart';
import 'screens/splash.dart';
import 'components/glass.dart';
import 'services/jiosaavn.dart';
import 'services/systemconfig.dart';
import 'services/audiohandler.dart';
import 'services/localnotification.dart';
import 'shared/constants.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.init();
  packageInfo = await PackageInfo.fromPlatform();

  await initNotifications();
  await SystemUiConfigurator.configure();

  runApp(ToastificationWrapper(child: ProviderScope(child: const MyApp())));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    // Deep links
    _linkSubscription = AppLinks().uriLinkStream.listen((uri) {
      debugPrint('onAppLink: $uri');
    });
    // Await the audioHandler FutureProvider
    await ref.read(audioHandlerProvider.future);
    await saavn.initBaseUrl();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(audioHandlerProvider);

    final ThemeData aureTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AureColors.bg,
      colorScheme: const ColorScheme.light(
        primary: AureColors.ink,
        onPrimary: Colors.white,
        secondary: AureColors.inkSoft,
        surface: Colors.white,
        onSurface: AureColors.ink,
      ),
      canvasColor: AureColors.bg,
      fontFamily: 'SpotifyMix',
      textTheme: ThemeController().spotifyTextTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AureColors.bgTop,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AureColors.ink,
        elevation: 0,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AURÉ',
      theme: aureTheme,
      darkTheme: aureTheme,
      themeMode: ThemeMode.light,
      onGenerateRoute: (settings) {
        Widget page;
        switch (settings.name) {
          case '/search':
            page = const Search();
            break;
          case '/library':
            page = const LibraryPage();
            break;
          default:
            page = const AureSplash(child: Home());
        }
        return PageTransition(
          type: PageTransitionType.rightToLeft,
          child: page,
          settings: settings,
          duration: const Duration(milliseconds: 300),
          reverseDuration: const Duration(milliseconds: 300),
        );
      },
    );
  }
}
