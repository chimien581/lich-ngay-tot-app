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
  bool _showPromptBar = true;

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

  Future<void> _sendQuestion(String raw) async {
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
        FocusScope.of(context).unfocus();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Vui lòng đăng nhập Google và mở khung chat NotebookLM bên dưới trước khi gửi.'),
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

  List<String> _buildQuickPrompts() {
    final p = widget.profileService.profile;
    if (p.isConfigured) {
      final l = LunarCalendarEngine.solarToLunar(p.birthDate!.day, p.birthDate!.month, p.birthDate!.year);
      final canChi = LunarCalendarEngine.canChiYear(l.year);
      final gender = p.isMale ? 'Nam' : 'Nữ';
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
  }

  @override
  Widget build(BuildContext context) {
    final prompts = _buildQuickPrompts();

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('AI Tử Vi (NotebookLM)', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
            Text('Hỏi đáp chuyên sâu từ kho tri thức Tử Vi', style: TextStyle(fontSize: 10.5, color: Colors.white70)),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: VoiceService.instance,
            builder: (ctx, _) {
              final speaking = VoiceService.instance.isSpeaking &&
                  VoiceService.instance.activeSpeakId == 'notebooklm_answer';
              return IconButton(
                onPressed: _readLatestAnswer,
                icon: Icon(speaking ? Icons.stop_circle : Icons.volume_up),
                tooltip: speaking ? 'Dừng đọc' : 'Nghe AI đọc câu trả lời',
              );
            },
          ),
          IconButton(
            icon: Icon(_showPromptBar ? Icons.expand_less : Icons.expand_more),
            tooltip: 'Ẩn/hiện thanh hỏi nhanh',
            onPressed: () => setState(() => _showPromptBar = !_showPromptBar),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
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
          if (_showPromptBar)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _questionCtrl,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _sendQuestion,
                          decoration: InputDecoration(
                            hintText: 'Hỏi AI Tử Vi (gõ hoặc nói)...',
                            suffixIcon: VoiceInputButton(
                              controller: _questionCtrl,
                              tooltip: 'Nói câu hỏi Tử Vi',
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => _sendQuestion(_questionCtrl.text),
                        child: const Text('Hỏi', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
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
                        backgroundColor: AppTheme.blushPink,
                        side: const BorderSide(color: AppTheme.blushBorder),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        onPressed: () {
                          _questionCtrl.text = prompts[i];
                          _sendQuestion(prompts[i]);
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
