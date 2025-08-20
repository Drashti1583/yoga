import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/yoga_session.dart';

enum PlayerState { idle, playing, paused, completed }

class SessionController extends ChangeNotifier {
  final YogaSession session;
  final int loopCountOverride;
  final AudioPlayer _player = AudioPlayer();
  int _stepIndex = 0;
  int _loopIteration = 0; // for 'loop' type
  int _elapsedSecInStep = 0;
  PlayerState _state = PlayerState.idle;
  Timer? _ticker;

  SessionController({required this.session, int? loopCount})
      : loopCountOverride = loopCount ?? session.defaultLoopCount;

  PlayerState get state => _state;
  int get stepIndex => _stepIndex;
  SequenceStep get currentStep => session.sequence[_stepIndex];
  int get elapsedSecInStep => _elapsedSecInStep;
  int get stepDuration => currentStep.durationSec;
  double get progress =>
      stepDuration == 0 ? 0.0 : (_elapsedSecInStep / stepDuration).clamp(0.0, 1.0);

  ScriptCue get currentCue {
    final t = _elapsedSecInStep;
    for (final c in currentStep.script) {
      if (t >= c.startSec && t < c.endSec) return c;
    }
    // fallback to last
    return currentStep.script.isNotEmpty ? currentStep.script.last : ScriptCue(text: '', startSec: 0, endSec: stepDuration, imageRef: '');
  }

  String _audioPathForRef(String ref) {
    final file = session.assets.audio[ref] ?? '';
    return 'assets/audio/$file';
  }

  Future<void> start() async {
    _state = PlayerState.playing;
    _stepIndex = 0;
    _loopIteration = 0;
    _elapsedSecInStep = 0;
    await _playCurrentAudio();
    _startTicker();
    notifyListeners();
  }

  Future<void> _playCurrentAudio() async {
    final src = _audioPathForRef(currentStep.audioRef);
    try {
      await _player.setAudioSource(AudioSource.asset(src));
      await _player.play();
    } catch (_) {
      // ignore missing asset in dev
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_state != PlayerState.playing) return;
      _elapsedSecInStep++;
      if (_elapsedSecInStep >= stepDuration) {
        _advance();
      } else {
        notifyListeners();
      }
    });
  }

  Future<void> pause() async {
    if (_state != PlayerState.playing) return;
    _state = PlayerState.paused;
    await _player.pause();
    notifyListeners();
  }

  Future<void> resume() async {
    if (_state != PlayerState.paused) return;
    _state = PlayerState.playing;
    await _player.play();
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    if (_state == PlayerState.playing) {
      await pause();
    } else if (_state == PlayerState.paused) {
      await resume();
    } else if (_state == PlayerState.idle || _state == PlayerState.completed) {
      await start();
    }
  }

  Future<void> next() async {
    _elapsedSecInStep = 0;
    await _player.stop();
    _advance(forceNext: true);
  }

  Future<void> previous() async {
    if (_stepIndex > 0) {
      _elapsedSecInStep = 0;
      _stepIndex--;
      _loopIteration = 0;
      await _playCurrentAudio();
      notifyListeners();
    }
  }

  Future<void> _advance({bool forceNext = false}) async {
    // Handle loop logic
    if (currentStep.type == 'loop' && !forceNext) {
      final totalLoops = loopCountOverride;
      if (_loopIteration + 1 < totalLoops) {
        _loopIteration++;
        _elapsedSecInStep = 0;
        await _playCurrentAudio();
        notifyListeners();
        return;
      }
    }
    // move to next step
    if (_stepIndex < session.sequence.length - 1) {
      _stepIndex++;
      _loopIteration = 0;
      _elapsedSecInStep = 0;
      await _playCurrentAudio();
      notifyListeners();
    } else {
      // complete
      _ticker?.cancel();
      _state = PlayerState.completed;
      try { await _player.stop(); } catch (_) {}
      notifyListeners();
    }
  }

  void seekToCueStart() {
    final cue = currentCue;
    _elapsedSecInStep = cue.startSec;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _player.dispose();
    super.dispose();
  }
}
