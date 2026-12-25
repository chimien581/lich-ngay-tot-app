import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../services/user_profile_service.dart';
import '../services/voice_service.dart';
import '../widgets/voice_input_button.dart';

class AiTuViScreen extends StatefulWidget {
  final UserProfileService profileService;

  const AiTuViScreen({super.key, required this.profileService});

  @override
  State<AiTuViScreen> createState() => _AiTuViScreenState();
}

class _AiTuViScreenState extends State<AiTuViScreen> {
  static const String notebookUrl =
      'https://notebook.google.com/notebook/ad66bde3-8c0e-47c0-9a88-8e46340dbe24';

  WebViewController? _controller;
  final TextEditingController _questionCtrl = TextEditingController();
  bool _loading = true;
  int _progress = 0;
  bool _showComposer = true;
  int _aiMode = 0; // 0: Hỏi đáp Tử Vi, 1: Tạo nội dung NotebookLM

  @override
  void initState() {
    super.initState();
    if (WebViewPlatform.instance != null) {
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setUserAgent(
          'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
        )
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (p) {
              if (mounted) setState(() => _progress = p);
            },
            onPageStarted: (_) {
              if (mounted) setState(() => _loading = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _loading = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(notebookUrl));
    } else {
      _loading = false;
    }
  }

  @override
  void dispose() {
    _questionCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendToNotebookLm(String raw) async {
    final q = raw.trim();
    if (q.isEmpty || _controller == null) return;

    final escaped = jsonEncode(q);
    final js = '''
      (function() {
        var text = $escaped;
        var input = document.querySelector('textarea') || document.querySelector('[contenteditable="true"]');
        if (!input) return false;
        input.focus();
        if (input.tagName === 'TEXTAREA' || input.tagName === 'INPUT') {
          var setter = Object.getOwnPropertyDescriptor(window.HTMLTextAreaElement.prototype, 'value')?.set;
          if (setter) setter.call(input, text);
          else input.value = text;
          input.dispatchEvent(new Event('input', { bubbles: true }));
        } else {
          input.innerText = text;
          input.dispatchEvent(new Event('input', { bubbles: true }));
        }
        setTimeout(function() {
          var btn = document.querySelector('button[aria-label*="Send"], button[aria-label*="Gửi"], button[type="submit"]');
          if (btn && !btn.disabled) {
            btn.click();
          } else {
            input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', code: 'Enter', keyCode: 13, bubbles: true }));
          }
        }, 150);
        return true;
      })();
    ''';

    try {
      final res = await _controller!.runJavaScriptReturningResult(js);
      if (res.toString() == 'true') {
        _questionCtrl.clear();
        if (mounted) FocusScope.of(context).unfocus();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng đăng nhập Google và mở sổ tay NotebookLM bên dưới trước khi gửi.'),
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _readLatestAnswer() async {
    if (_controller == null) return;
    final voice = VoiceService.instance;
    if (voice.isSpeaking && voice.activeSpeakId == 'notebooklm_answer') {
      await voice.stopSpeaking();
      return;
    }

    const js = '''
      (function() {
        var candidates = document.querySelectorAll(
          '.message-text, .response-content, .chat-message, [class*="model-response"], [class*="answer"], article, main p'
        );
        var texts = [];
        for (var i = 0; i < candidates.length; i++) {
          var t = (candidates[i].innerText || '').trim();
          if (t.length > 30) texts.push(t);
        }
        if (texts.length === 0) return '';
        return texts[texts.length - 1];
      })();
    ''';

    try {
      final raw = await _controller!.runJavaScriptReturningResult(js);
      String text = raw.toString();
      if (text.startsWith('"') && text.endsWith('"')) {
        text = jsonDecode(text) as String;
      }
      text = text.trim();
      if (text.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chưa tìm thấy câu trả lời trên trang để đọc.')),
          );
        }
        return;
      }
      await voice.speak(text, id: 'notebooklm_answer');
    } catch (_) {}
  }

  List<String> _buildPrompts() {
    final p = widget.profileService.profile;
    final hasProfile = p.isConfigured;
    final canChi = hasProfile
        ? LunarCalendarEngine.canChiYear(
            LunarCalendarEngine.solarToLunar(p.birthDate!.day, p.birthDate!.month, p.birthDate!.year).year,
          )
        : '';
    final gender = p.isMale ? 'Nam' : 'Nữ';

    if (_aiMode == 0) {
      if (hasProfile) {
        return [
          'Luận giải tử vi năm 2026 cho tuổi $canChi ($gender, sinh ${p.birthDate!.day}/${p.birthDate!.month}/${p.birthDate!.year})',
          'Xem sao hạn & cách hóa giải cho tuổi $canChi năm 2026',
          'Tuổi $canChi hợp hướng nhà và màu sắc nào?',
          'Công danh, tài lộc và tình duyên của tuổi $canChi',
        ];
      }
      return const [
        'Tổng quan tử vi 12 con giáp năm 2026',
        'Cách xem lá số tử vi và cung Mệnh - Thân',
        'Cách hóa giải sao hạn Thái Bạch, La Hầu, Kế Đô',
        'Xem ngày tốt xấu và giờ hoàng đạo khi khởi sự',
      ];
    } else {
      // Studio / Content Creation prompts for NotebookLM
      final target = hasProfile ? 'cho tuổi $canChi ($gender)' : 'cho gia chủ';
      return [
        'Tạo bài luận giải Tử Vi chi tiết $target theo 12 cung lá số',
        'Tạo bảng tóm tắt vận hạn 12 tháng năm 2026 $target',
        'Tạo dàn ý kịch bản Audio Podcast giải mã Tử Vi & Phong Thủy',
        'Tổng hợp các câu hỏi thường gặp (FAQ) về Cải vận & Hóa giải sao hạn',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final prompts = _buildPrompts();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFFFFD875), size: 20),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Tử Vi • NotebookLM', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text('Hỏi đáp & Sáng tạo nội dung bằng giọng nói', style: TextStyle(fontSize: 10.5, color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(_showComposer ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
            tooltip: _showComposer ? 'Thu gọn bảng hỏi' : 'Mở bảng hỏi AI',
            onPressed: () => setState(() => _showComposer = !_showComposer),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại NotebookLM',
            onPressed: () => _controller?.reload(),
          ),
          IconButton(
            icon: const Icon(Icons.open_in_new),
            tooltip: 'Mở bằng trình duyệt',
            onPressed: () => launchUrl(Uri.parse(notebookUrl), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showComposer)
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppTheme.blushPink, Colors.white],
                ),
                border: const Border(bottom: BorderSide(color: AppTheme.borderGray)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mode Switcher: Hỏi đáp vs Tạo nội dung NotebookLM
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.chat_bubble_outline, size: 16),
                        label: Text('Hỏi đáp Tử Vi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.auto_fix_high, size: 16),
                        label: Text('Tạo nội dung NotebookLM', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ],
                    selected: {_aiMode},
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: WidgetStateProperty.resolveWith((s) {
                        if (s.contains(WidgetState.selected)) return AppTheme.primaryRed;
                        return Colors.white;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((s) {
                        if (s.contains(WidgetState.selected)) return Colors.white;
                        return AppTheme.textDark;
                      }),
                    ),
                    onSelectionChanged: (s) => setState(() => _aiMode = s.first),
                  ),
                  const SizedBox(height: 10),

                  // Voice-Integrated Multi-line Prompt Box
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.65), width: 1.4),
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _questionCtrl,
                            minLines: 1,
                            maxLines: 3,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _sendToNotebookLm,
                            decoration: InputDecoration(
                              hintText: _aiMode == 0
                                  ? 'Nói hoặc nhập câu hỏi Tử Vi cho NotebookLM...'
                                  : 'Nói hoặc nhập yêu cầu tạo nội dung (bài luận, tóm tắt, podcast)...',
                              hintStyle: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(vertical: 6),
                            ),
                          ),
                        ),
                        VoiceInputButton(
                          controller: _questionCtrl,
                          tooltip: _aiMode == 0 ? 'Nói câu hỏi' : 'Nói yêu cầu tạo nội dung',
                        ),
                      ],
                    ),
                  ),

                  // Live Listening Indicator
                  AnimatedBuilder(
                    animation: VoiceService.instance,
                    builder: (ctx, _) {
                      if (!VoiceService.instance.isListening) return const SizedBox.shrink();
                      return const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            Icon(Icons.graphic_eq, size: 15, color: AppTheme.primaryRed),
                            SizedBox(width: 5),
                            Text(
                              'Đang nghe giọng nói tiếng Việt...',
                              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.primaryRed),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  // Action Row: Send + AI Read Answer
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryRed,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          icon: Icon(_aiMode == 0 ? Icons.send : Icons.auto_fix_high, size: 17),
                          label: Text(
                            _aiMode == 0 ? 'Gửi câu hỏi' : 'Tạo nội dung',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                          onPressed: () => _sendToNotebookLm(_questionCtrl.text),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedBuilder(
                        animation: VoiceService.instance,
                        builder: (ctx, _) {
                          final speaking = VoiceService.instance.isSpeaking &&
                              VoiceService.instance.activeSpeakId == 'notebooklm_answer';
                          return OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: speaking ? Colors.white : AppTheme.primaryRed,
                              backgroundColor: speaking ? AppTheme.textDark : Colors.white,
                              side: BorderSide(color: speaking ? AppTheme.textDark : AppTheme.primaryRed),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            ),
                            onPressed: _readLatestAnswer,
                            icon: Icon(speaking ? Icons.stop_rounded : Icons.volume_up_rounded, size: 18),
                            label: Text(
                              speaking ? 'Dừng đọc' : 'Nghe AI đọc',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Quick Prompt Chips
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: prompts.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (ctx, i) => ActionChip(
                        label: Text(
                          prompts[i],
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppTheme.blushBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        onPressed: () {
                          _questionCtrl.text = prompts[i];
                          _sendToNotebookLm(prompts[i]);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_loading)
            LinearProgressIndicator(
              value: _progress > 0 ? _progress / 100.0 : null,
              color: AppTheme.goldAccent,
              backgroundColor: AppTheme.blushPink,
              minHeight: 3,
            ),
          Expanded(
            child: _controller != null
                ? WebViewWidget(controller: _controller!)
                : const Center(
                    child: Text(
                      'NotebookLM AI Tử Vi sẵn sàng trên thiết bị Android.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
