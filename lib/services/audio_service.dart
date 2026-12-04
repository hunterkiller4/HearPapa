import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

enum AudioPlaybackStatus { idle, loading, playing, paused, stopped, error }

class AudioService {
  AudioService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  AudioSession? _session;
  final _statusController =
      StreamController<AudioPlaybackStatus>.broadcast();
  AudioPlaybackStatus _status = AudioPlaybackStatus.idle;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSubscription;
  StreamSubscription<void>? _noiseSubscription;

  AudioPlaybackStatus get status => _status;
  Stream<AudioPlaybackStatus> get statusStream => _statusController.stream;

  Future<void> initialize() async {
    _session = await AudioSession.instance;
    await _session!.configure(const AudioSessionConfiguration.music());
    await _session!.setActive(true);

    _interruptionSubscription = _session!.interruptionEventStream.listen(
      (event) {
        if (event.begin) {
          stop();
        }
      },
    );
    _noiseSubscription = _session!.becomingNoisyEventStream.listen(
      (_) => stop(),
    );

    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _setStatus(AudioPlaybackStatus.stopped);
      }
    });
  }

  Future<bool> playAsset(String assetPath) async {
    await stop();
    _setStatus(AudioPlaybackStatus.loading);
    try {
      await _session?.setActive(true);
      await _player.setAsset(assetPath);
      await _player.setSpeed(1.0);
      await _player.play();
      _setStatus(AudioPlaybackStatus.playing);
      return true;
    } catch (_) {
      _setStatus(AudioPlaybackStatus.error);
      return false;
    }
  }

  Future<void> pause() async {
    await _player.pause();
    _setStatus(AudioPlaybackStatus.paused);
  }

  Future<void> resume() async {
    await _session?.setActive(true);
    await _player.play();
    _setStatus(AudioPlaybackStatus.playing);
  }

  Future<void> replay() async {
    await _player.seek(Duration.zero);
    await resume();
  }

  Future<void> stop() async {
    await _player.stop();
    await _session?.setActive(false);
    _setStatus(AudioPlaybackStatus.stopped);
  }

  Future<void> setSpeed(double speed) async {
    final safeSpeed = speed.clamp(0.75, 1.5).toDouble();
    await _player.setSpeed(safeSpeed);
  }

  Future<void> dispose() async {
    await _interruptionSubscription?.cancel();
    await _noiseSubscription?.cancel();
    await _player.dispose();
    await _statusController.close();
  }

  void _setStatus(AudioPlaybackStatus status) {
    _status = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }
}

class AudioLifecyclePolicy {
  const AudioLifecyclePolicy._();

  static bool shouldResumeAfterInterruption = false;

  static bool shouldStopForLifecycleChange(AppLifecycleState state) {
    return state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached;
  }
}
