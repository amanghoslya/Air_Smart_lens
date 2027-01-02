import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Clicks on the power wheels and the app's few sounds (add to cart, remove,
/// wishlist, shortfall, cancel, order placed), with haptics.
///
/// The HTML app synthesised these with Web Audio; here they are short WAV files
/// rendered from the same recipes (assets/sounds). All follow the Sound and
/// vibration switch.
class SoundService {
  bool enabled = true;
  final Map<String, List<AudioPlayer>> _pool = {};
  final Map<String, int> _next = {};
  DateTime _lastHaptic = DateTime.fromMillisecondsSinceEpoch(0);

  static const _files = ['tick_minor', 'tick_major', 'tick_edge', 'add', 'remove', 'heart_on', 'heart_off', 'warn', 'cancel', 'whoosh', 'thud', 'celebrate'];

  Future<void> init() async {
    try {
      await AudioPlayer.global.setAudioContext(AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers, respectSilence: true).build());
    } catch (_) {}
    // Loaded in the background so app start does not wait for it.
    unawaited(_load());
  }

  Future<void> _load() async {
    for (final f in _files) {
      // Ticks can fire quickly on a fast flick, so they get a few players each.
      final n = f.startsWith('tick') ? 4 : 1;
      final players = <AudioPlayer>[];
      for (var i = 0; i < n; i++) {
        final p = AudioPlayer();
        try {
          await p.setPlayerMode(PlayerMode.lowLatency);
        } catch (_) {}
        try {
          await p.setReleaseMode(ReleaseMode.stop);
          // One player at a time, each waiting until its sound is loaded. In
          // Android's low-latency mode, players of the same file share the
          // first player's loaded sound; a player set up while that load is
          // still running never gets it and stays silent. With four tick
          // players loaded together, only one in four wheel steps clicked.
          await p.setSource(AssetSource('sounds/$f.wav')).timeout(const Duration(seconds: 5));
          players.add(p);
        } catch (_) {
          unawaited(p.dispose().catchError((_) {}));
        }
      }
      _pool[f] = players;
    }
  }

  void _play(String name) {
    if (!enabled) return;
    final players = _pool[name];
    if (players == null || players.isEmpty) return;
    final i = _next[name] ?? 0;
    _next[name] = (i + 1) % players.length;
    final p = players[i];
    unawaited(() async {
      try {
        await p.stop();
        await p.resume();
      } catch (_) {}
    }());
  }

  void _haptic(Future<void> Function() fn) {
    if (!enabled) return;
    final now = DateTime.now();
    if (now.difference(_lastHaptic).inMilliseconds < 28) return;
    _lastHaptic = now;
    unawaited(fn().catchError((_) {}));
  }

  /// One wheel step: 'minor', 'major' (whole powers) or 'edge' (ends of the range).
  void tick(String kind) {
    _play('tick_$kind');
    _haptic(
      kind == 'minor'
          ? HapticFeedback.selectionClick
          : kind == 'major'
              ? HapticFeedback.lightImpact
              : HapticFeedback.mediumImpact,
    );
  }

  void add() {
    _haptic(HapticFeedback.lightImpact);
    _play('add');
  }

  void remove() {
    _haptic(HapticFeedback.selectionClick);
    _play('remove');
  }

  void heart(bool on) {
    _haptic(HapticFeedback.lightImpact);
    _play(on ? 'heart_on' : 'heart_off');
  }

  void toggle() => tick('minor');

  void warn() {
    _haptic(HapticFeedback.mediumImpact);
    _play('warn');
  }

  void cancel() {
    _haptic(HapticFeedback.mediumImpact);
    _play('cancel');
  }

  void whoosh() => _play('whoosh');
  void thud() => _play('thud');

  void celebrate() {
    _play('celebrate');
    _haptic(HapticFeedback.heavyImpact);
  }

  void dispose() {
    for (final l in _pool.values) {
      for (final p in l) {
        unawaited(p.dispose());
      }
    }
  }
}
