import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'core/constants/app_constants.dart';
import 'core/storage/local_storage.dart';
import 'features/player/data/audio_handler.dart';
import 'features/player/application/player_controller.dart';
import 'features/settings/presentation/settings_page.dart';

late ManKasPlayer _playerInstance;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await localStorage.init();

  // Global error widget for release builds
  if (!kIsWeb && kReleaseMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) {
      developer.log('Flutter error: ${details.exception}', name: 'ManKas', error: details.exception, stackTrace: details.stack);
      return Material(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 8),
                const Text('Une erreur est survenue', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${details.exception}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      );
    };
  }

  if (!kIsWeb) {
    await JustAudioBackground.init(
      androidNotificationChannelId: AppConstants.androidNotificationChannelId,
      androidNotificationChannelName: AppConstants.androidNotificationChannelName,
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: false,
    );
  }

  _playerInstance = ManKasPlayer();

  // Run app in a Zone to catch all async errors
  runZonedGuarded<Future<void>>(() async {
    runApp(
      ProviderScope(
        overrides: [
          manKasPlayerProvider.overrideWithValue(_playerInstance),
        ],
        child: const ManKasApp(),
      ),
    );
  }, (error, stackTrace) {
    developer.log('Unhandled async error: $error', name: 'ManKas', error: error, stackTrace: stackTrace);
  });
}

class ManKasApp extends ConsumerStatefulWidget {
  const ManKasApp({super.key});

  @override
  ConsumerState<ManKasApp> createState() => _ManKasAppState();
}

class _ManKasAppState extends ConsumerState<ManKasApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _playerInstance.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      _playerInstance.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final seedColor = ref.watch(seedColorProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light(seed: seedColor),
      darkTheme: AppTheme.dark(seed: seedColor),
      themeMode: themeMode,
      routerConfig: routerProvider,
      debugShowCheckedModeBanner: false,
    );
  }
}
