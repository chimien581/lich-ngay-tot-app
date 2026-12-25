import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService extends ChangeNotifier {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _ttsInitialized = false;
  bool _sttInitialized = false;
  bool _isSpeaking = false;
  bool _isListening = false;
  String _activeSpeakId = '';
  double _speechRate = 0.48;

  final List<String> _chunks = [];
  int _chunkIdx = 0;

  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;
  String get activeSpeakId => _activeSpeakId;
  double get speechRate => _speechRate;

  Future<void> _ensureTts() async {
    if (_ttsInitialized) return;
    _ttsInitialized = true;
    try {
      await _tts.setLanguage('vi-VN');
      await _tts.setSpeechRate(_speechRate);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _tts.setCompletionHandler(() {
        if (_chunkIdx + 1 < _chunks.length && _isSpeaking) {
          _chunkIdx++;
          _tts.speak(_chunks[_chunkIdx]);
        } else {
          _isSpeaking = false;
          _activeSpeakId = '';
          _chunks.clear();
          notifyListeners();
        }
      });
      _tts.setCancelHandler(() {
        _isSpeaking = false;
        _activeSpeakId = '';
        _chunks.clear();
        notifyListeners();
      });
      _tts.setErrorHandler((_) {
        _isSpeaking = false;
        _activeSpeakId = '';
        _chunks.clear();
        notifyListeners();
      });
    } catch (_) {}
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.3, 0.8);
    await _tts.setSpeechRate(_speechRate);
    notifyListeners();
  }

  Future<void> speak(String text, {String id = 'default'}) async {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return;

    if (_isSpeaking && _activeSpeakId == id) {
      await stopSpeaking();
      return;
    }

    await stopSpeaking();
    await _ensureTts();

    _chunks
      ..clear()
      ..addAll(_splitIntoChunks(clean, 1500));
    _chunkIdx = 0;
    _isSpeaking = true;
    _activeSpeakId = id;
    notifyListeners();

    try {
      await _tts.speak(_chunks[0]);
    } catch (_) {
      _isSpeaking = false;
      _activeSpeakId = '';
      notifyListeners();
    }
  }

  Future<void> stopSpeaking() async {
    _isSpeaking = false;
    _activeSpeakId = '';
    _chunks.clear();
    try {
      await _tts.stop();
    } catch (_) {}
    notifyListeners();
  }

  Future<bool> toggleListening({
    required ValueChanged<String> onResult,
    VoidCallback? onUnavailable,
  }) async {
    if (_isListening) {
      await stopListening();
      return false;
    }

    if (_isSpeaking) {
      await stopSpeaking();
    }

    try {
      if (!_sttInitialized) {
        _sttInitialized = await _stt.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              _isListening = false;
              notifyListeners();
            }
          },
          onError: (_) {
            _isListening = false;
            notifyListeners();
          },
        );
      }

      if (!_sttInitialized) {
        onUnavailable?.call();
        return false;
      }

      _isListening = true;
      notifyListeners();

      await _stt.listen(
        localeId: 'vi_VN',
        listenOptions: SpeechListenOptions(partialResults: true),
        onResult: (res) {
          if (res.recognizedWords.isNotEmpty) {
            onResult(res.recognizedWords);
          }
          if (res.finalResult) {
            _isListening = false;
            notifyListeners();
          }
        },
      );
      return true;
    } catch (_) {
      _isListening = false;
      notifyListeners();
      onUnavailable?.call();
      return false;
    }
  }

  Future<void> stopListening() async {
    _isListening = false;
    try {
      await _stt.stop();
    } catch (_) {}
    notifyListeners();
  }

  static List<String> _splitIntoChunks(String text, int maxLen) {
    if (text.length <= maxLen) return [text];
    final List<String> out = [];
    int start = 0;
    while (start < text.length) {
      int end = (start + maxLen).clamp(0, text.length);
      if (end < text.length) {
        final dot = text.lastIndexOf('.', end);
        if (dot > start + maxLen ~/ 2) {
          end = dot + 1;
        }
      }
      out.add(text.substring(start, end).trim());
      start = end;
    }
    return out;
  }
}
