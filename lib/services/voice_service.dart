import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

class _SpeakChunk {
  final int segmentIndex;
  final String text;

  const _SpeakChunk({required this.segmentIndex, required this.text});
}

class VietnameseTtsNormalizer {
  static const Map<String, String> _romanMap = {
    'XII': 'mười hai la mã',
    'XI': 'mười một la mã',
    'X': 'mười la mã',
    'IX': 'chín la mã',
    'VIII': 'tám la mã',
    'VII': 'bảy la mã',
    'VI': 'sáu la mã',
    'IV': 'bốn la mã',
    'V': 'năm la mã',
    'III': 'ba la mã',
    'II': 'hai la mã',
    'I': 'một la mã',
  };

  static String normalize(String input) {
    String s = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return '';

    // 1. Website & domain pronunciation
    s = s.replaceAllMapped(
      RegExp(r'https?://(?:www\.)?', caseSensitive: false),
      (_) => '',
    );
    s = s.replaceAll(RegExp(r'lichngaytot\.com', caseSensitive: false), 'lịch ngày tốt chấm com');
    s = s.replaceAll(RegExp(r'kientruchcg\.com', caseSensitive: false), 'kiến trúc hát xê gờ chấm com');
    s = s.replaceAll(RegExp(r'notebook\.google\.com', caseSensitive: false), 'nốt búc gu gồ chấm com');
    s = s.replaceAllMapped(
      RegExp(r'([a-zA-Z0-9-]+)\.(com\.vn|com|vn|org|net)\b', caseSensitive: false),
      (m) => '${m.group(1)} chấm ${m.group(2)!.replaceAll('.', ' chấm ')}',
    );

    // 2. Roman numerals (e.g. "I.", "II.", "III ", "IV:")
    s = s.replaceAllMapped(
      RegExp(r'(?:^|\s)(XII|XI|X|IX|VIII|VII|VI|IV|V|III|II|I)(?=[\.\:\)\s]|$)'),
      (m) {
        final key = m.group(1)!;
        final lead = m.group(0)!.startsWith(' ') ? ' ' : '';
        return '$lead${_romanMap[key] ?? key}';
      },
    );

    // 3. Abbreviations & domain symbols
    s = s.replaceAll(RegExp(r'\bTP\.?\s*HCM\b', caseSensitive: false), 'Thành phố Hồ Chí Minh');
    s = s.replaceAll(RegExp(r'(^|\s)ÂL(?=\s|,|\.|$)'), r'$1').isEmpty ? s : s.replaceAllMapped(RegExp(r'(^|\s)ÂL(?=\s|,|\.|$)'), (m) => '${m.group(1)}Âm lịch');
    s = s.replaceAll(RegExp(r'\bDL\b'), 'Dương lịch');
    s = s.replaceAll(RegExp(r'\bWC\b', caseSensitive: false), 'nhà vệ sinh');
    s = s.replaceAll(RegExp(r'\bFAQ\b', caseSensitive: false), 'câu hỏi thường gặp');
    s = s.replaceAll(RegExp(r'\bHCG\b'), 'Hát Xê Gờ');
    s = s.replaceAllMapped(RegExp(r'(\d+)\s*cm\b', caseSensitive: false), (m) => '${m.group(1)} xăng ti mét');
    s = s.replaceAllMapped(RegExp(r'(\d+)\s*mm\b', caseSensitive: false), (m) => '${m.group(1)} mi li mét');
    s = s.replaceAll(RegExp(r'm2|m²'), 'mét vuông');
    s = s.replaceAll('%', ' phần trăm');
    s = s.replaceAll('°', ' độ');
    s = s.replaceAll('→', ' sang ');
    s = s.replaceAll('->', ' sang ');
    s = s.replaceAll('↔', ' với ');

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class VoiceService extends ChangeNotifier {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  static const _kRate = 'voice_rate';
  static const _kPitch = 'voice_pitch';
  static const _kRegion = 'voice_region'; // 'auto', 'bac', 'nam'
  static const _kGender = 'voice_gender'; // 'female', 'male'

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();

  bool _ttsInitialized = false;
  bool _sttInitialized = false;
  bool _isSpeaking = false;
  bool _isListening = false;
  String _activeSpeakId = '';
  double _speechRate = 0.48;
  double _pitch = 1.05;
  String _region = 'auto';
  String _gender = 'female';

  final List<_SpeakChunk> _chunks = [];
  int _chunkIdx = 0;

  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;
  String get activeSpeakId => _activeSpeakId;
  double get speechRate => _speechRate;
  double get pitch => _pitch;
  String get region => _region;
  String get gender => _gender;

  int? get currentSegmentIndex {
    if (!_isSpeaking || _chunkIdx < 0 || _chunkIdx >= _chunks.length) {
      return null;
    }
    return _chunks[_chunkIdx].segmentIndex;
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _speechRate = prefs.getDouble(_kRate) ?? 0.48;
    _pitch = prefs.getDouble(_kPitch) ?? 1.05;
    _region = prefs.getString(_kRegion) ?? 'auto';
    _gender = prefs.getString(_kGender) ?? 'female';
    notifyListeners();
  }

  Future<void> updateSettings({
    double? rate,
    String? region,
    String? gender,
  }) async {
    if (rate != null) _speechRate = rate.clamp(0.3, 0.75);
    if (region != null) _region = region;
    if (gender != null) {
      _gender = gender;
      _pitch = gender == 'male' ? 0.86 : 1.08;
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_kRate, _speechRate);
    await prefs.setDouble(_kPitch, _pitch);
    await prefs.setString(_kRegion, _region);
    await prefs.setString(_kGender, _gender);

    if (_ttsInitialized) {
      await _applyVoiceConfig();
    }
  }

  Future<void> _applyVoiceConfig() async {
    try {
      await _tts.setLanguage('vi-VN');
      await _tts.setSpeechRate(_speechRate);
      await _tts.setVolume(1.0);
      await _tts.setPitch(_pitch);

      final voices = await _tts.getVoices;
      if (voices is List) {
        final viVoices = voices
            .whereType<Map>()
            .where((v) => (v['locale']?.toString() ?? '').toLowerCase().contains('vi'))
            .toList();

        if (viVoices.isNotEmpty) {
          Map? chosen;
          for (final v in viVoices) {
            final name = (v['name']?.toString() ?? '').toLowerCase();
            final matchGender = _gender == 'male'
                ? (name.contains('male') || name.contains('-d-') || name.contains('-b-'))
                : (name.contains('female') || name.contains('-a-') || name.contains('-c-'));
            final matchRegion = _region == 'auto' ||
                (_region == 'nam' && (name.contains('south') || name.contains('nam') || name.contains('-c-') || name.contains('-d-'))) ||
                (_region == 'bac' && (name.contains('north') || name.contains('bac') || name.contains('-a-') || name.contains('-b-')));
            if (matchGender && matchRegion) {
              chosen = v;
              break;
            }
          }
          chosen ??= viVoices.firstWhere(
            (v) {
              final n = (v['name']?.toString() ?? '').toLowerCase();
              return _gender == 'male'
                  ? (n.contains('male') || n.contains('-d-') || n.contains('-b-'))
                  : (n.contains('female') || n.contains('-a-') || n.contains('-c-'));
            },
            orElse: () => viVoices.first,
          );
          await _tts.setVoice({
            'name': chosen['name'].toString(),
            'locale': chosen['locale'].toString(),
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _ensureTts() async {
    if (_ttsInitialized) return;
    _ttsInitialized = true;
    await _applyVoiceConfig();
    try {
      _tts.setCompletionHandler(() {
        if (_chunkIdx + 1 < _chunks.length && _isSpeaking) {
          _chunkIdx++;
          notifyListeners();
          _tts.speak(_chunks[_chunkIdx].text);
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

  Future<void> speak(String text, {String id = 'default'}) async {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return;
    await speakSegments([clean], id: id);
  }

  Future<void> speakSegments(List<String> segments, {String id = 'default'}) async {
    if (_isSpeaking && _activeSpeakId == id) {
      await stopSpeaking();
      return;
    }

    await stopSpeaking();
    await _ensureTts();
    await _applyVoiceConfig();

    _chunks.clear();
    for (int i = 0; i < segments.length; i++) {
      final normalized = VietnameseTtsNormalizer.normalize(segments[i]);
      if (normalized.isEmpty) continue;
      for (final sub in _splitIntoChunks(normalized, 850)) {
        _chunks.add(_SpeakChunk(segmentIndex: i, text: sub));
      }
    }

    if (_chunks.isEmpty) return;

    _chunkIdx = 0;
    _isSpeaking = true;
    _activeSpeakId = id;
    notifyListeners();

    try {
      await _tts.speak(_chunks[0].text);
    } catch (_) {
      _isSpeaking = false;
      _activeSpeakId = '';
      _chunks.clear();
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
        final dot = text.lastIndexOf(RegExp(r'[.!?]'), end);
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
