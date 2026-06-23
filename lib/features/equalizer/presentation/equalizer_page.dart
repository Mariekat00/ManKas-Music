import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../player/application/player_controller.dart';

class EqualizerPage extends ConsumerStatefulWidget {
  const EqualizerPage({super.key});
  @override
  ConsumerState<EqualizerPage> createState() => _EqualizerPageState();
}

class _EqualizerPageState extends ConsumerState<EqualizerPage> {
  double _volume = 1.0;
  double _speed = 1.0;
  double _pitch = 1.0;

  static const _presets = <String, Map<String, double>>{
    'Flat (Plat)': {'volume': 1.0, 'speed': 1.0, 'pitch': 1.0},
    'Bass Boost': {'volume': 1.3, 'speed': 1.0, 'pitch': 0.85},
    'Rock': {'volume': 1.1, 'speed': 1.05, 'pitch': 1.0},
    'Pop': {'volume': 1.05, 'speed': 1.0, 'pitch': 1.05},
    'Jazz': {'volume': 1.0, 'speed': 0.95, 'pitch': 1.0},
    'Nightcore': {'volume': 1.0, 'speed': 1.25, 'pitch': 1.2},
    'Ralenti': {'volume': 1.0, 'speed': 0.8, 'pitch': 0.85},
    'Personnalisé': {'volume': 1.0, 'speed': 1.0, 'pitch': 1.0},
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final playerState = ref.read(playerControllerProvider);
      _volume = playerState.currentSong != null ? 1.0 : 1.0;
      setState(() {});
    });
  }

  Future<void> _apply() async {
    final player = ref.read(playerControllerProvider.notifier).audioPlayer.player;
    try {
      await Future.wait([
        player.setVolume(_volume),
        player.setSpeed(_speed),
        player.setPitch(_pitch),
      ]);
    } catch (e) {
      developer.log('Equalizer apply error: $e', name: 'EqualizerPage');
    }
  }

  void _applyPreset(String name) {
    final preset = _presets[name];
    if (preset == null) return;
    setState(() {
      _volume = preset['volume']!;
      _speed = preset['speed']!;
      _pitch = preset['pitch']!;
    });
    _apply();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Égaliseur')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Préréglages', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presets.keys.map((name) {
              return ActionChip(label: Text(name), onPressed: () => _applyPreset(name));
            }).toList(),
          ),
          const Divider(height: 40),
          Text('Réglages manuels', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _slider('Volume', _volume, 0.0, 2.0, (v) { setState(() => _volume = v); _apply(); }),
          _slider('Vitesse', _speed, 0.5, 2.0, (v) { setState(() => _speed = v); _apply(); }),
          _slider('Hauteur (Pitch)', _pitch, 0.5, 2.0, (v) { setState(() => _pitch = v); _apply(); }),
        ],
      ),
    );
  }

  Widget _slider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(value.toStringAsFixed(2), style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 4),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}
