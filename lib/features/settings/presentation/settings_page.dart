import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/storage/local_storage.dart';
import '../../library/application/library_controller.dart';
import '../../player/application/player_controller.dart' as pc;

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        children: [
          // ── Appearance ──
          _sectionHeader(context, 'Apparence'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Mode sombre'),
            value: themeMode == ThemeMode.dark,
            onChanged: (v) {
              ref.read(themeModeProvider.notifier).state = v ? ThemeMode.dark : ThemeMode.light;
              localStorage.setThemeModeIndex(v ? 2 : 1);
            },
          ),
          ListTile(
            leading: const Icon(Icons.brightness_auto),
            title: const Text('Suivre le système'),
            trailing: Switch(
              value: themeMode == ThemeMode.system,
              onChanged: (v) {
                ref.read(themeModeProvider.notifier).state = v ? ThemeMode.system : ThemeMode.light;
                localStorage.setThemeModeIndex(0);
              },
            ),
          ),

          // ── Music ──
          _sectionHeader(context, 'Musique'),
          ListTile(
            leading: const Icon(Icons.equalizer),
            title: const Text('Égaliseur'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/equalizer'),
          ),
          ListTile(
            leading: const Icon(Icons.timer),
            title: const Text('Minuteur de sommeil'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showSleepTimerDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Scanner à nouveau la bibliothèque'),
            onTap: () async {
              await ref.read(libraryControllerProvider.notifier).loadSongs();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bibliothèque re-scannée')),
                );
              }
            },
          ),

          // ── Catalog ──
          _sectionHeader(context, 'Catalogue légal'),
          ListTile(
            leading: const Icon(Icons.explore),
            title: const Text('Télécharger de la musique libre'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/catalog'),
          ),

          // ── Stats ──
          _sectionHeader(context, 'Statistiques'),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Vos statistiques'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/stats'),
          ),

          // ── About ──
          _sectionHeader(context, 'À propos'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('ManKas Music Player'),
            subtitle: const Text('Version 2.0.0'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/about'),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _showSleepTimerDialog(BuildContext context, WidgetRef ref) {
    final st = ref.read(sleepTimerProvider);
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                st.active ? 'Minuteur actif' : 'Minuteur de sommeil',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            if (st.active)
              ListTile(
                leading: const Icon(Icons.timer_off),
                title: const Text('Annuler le minuteur'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).cancel();
                  Navigator.pop(context);
                },
              ),
            if (!st.active) ...[
              ListTile(
                leading: const Icon(Icons.timer),
                title: const Text('15 minutes'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).start(const Duration(minutes: 15));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer),
                title: const Text('30 minutes'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).start(const Duration(minutes: 30));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer),
                title: const Text('1 heure'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).start(const Duration(hours: 1));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.timer_off),
                title: const Text('Fin de la playlist'),
                onTap: () {
                  ref.read(sleepTimerProvider.notifier).startAtEndOfPlaylist();
                  Navigator.pop(context);
                },
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ── Theme Mode Provider ──
final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final idx = localStorage.themeModeIndex;
  return ThemeMode.values[idx.clamp(0, 2)];
});

// ── Sleep Timer ──
class SleepTimerState {
  final bool active;
  final Duration remaining;
  final bool atEndOfPlaylist;

  const SleepTimerState({this.active = false, this.remaining = Duration.zero, this.atEndOfPlaylist = false});

  SleepTimerState copyWith({bool? active, Duration? remaining, bool? atEndOfPlaylist}) {
    return SleepTimerState(
      active: active ?? this.active,
      remaining: remaining ?? this.remaining,
      atEndOfPlaylist: atEndOfPlaylist ?? this.atEndOfPlaylist,
    );
  }
}

class SleepTimerController extends StateNotifier<SleepTimerState> {
  Timer? _timer;
  StreamSubscription<int?>? _indexSub;
  final VoidCallback _onExpiry;

  SleepTimerController(this._onExpiry) : super(const SleepTimerState());

  void start(Duration duration) {
    _timer?.cancel();
    _indexSub?.cancel();
    state = SleepTimerState(active: true, remaining: duration);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.active || _timer == null) { cancel(); return; }
      state = state.copyWith(remaining: state.remaining - const Duration(seconds: 1));
      if (state.remaining.inSeconds <= 0) {
        _timer?.cancel();
        _timer = null;
        state = const SleepTimerState();
        _onExpiry();
      }
    });
  }

  void startAtEndOfPlaylist() {
    _timer?.cancel();
    state = const SleepTimerState(active: true, atEndOfPlaylist: true);
  }

  void listenToPlaylistEnd(Stream<int?> currentIndexStream, int totalSongs) {
    _indexSub?.cancel();
    _indexSub = currentIndexStream.listen((index) {
      if (!state.active || !state.atEndOfPlaylist) return;
      if (index != null && index >= totalSongs - 1) {
        _indexSub?.cancel();
        state = const SleepTimerState();
        _onExpiry();
      }
    });
  }

  void cancel() {
    _timer?.cancel();
    _indexSub?.cancel();
    _timer = null;
    _indexSub = null;
    state = const SleepTimerState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _indexSub?.cancel();
    super.dispose();
  }
}

final sleepTimerProvider = StateNotifierProvider<SleepTimerController, SleepTimerState>((ref) {
  return SleepTimerController(() {
    ref.read(pc.playerControllerProvider.notifier).pause();
  });
});
