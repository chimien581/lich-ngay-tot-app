import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../core/hcg_feng_shui.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/user_profile_service.dart';
import '../services/voice_service.dart';
import '../widgets/birth_profile_dialog.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/voice_read_button.dart';
import '../widgets/voice_settings_dialog.dart';

class _ChatMessage {
  final bool isUser;
  final String text;
  final String id;

  const _ChatMessage({
    required this.isUser,
    required this.text,
    required this.id,
  });
}

class AiTuViScreen extends StatefulWidget {
  final UserProfileService profileService;
  final AuthService authService;

  const AiTuViScreen({
    super.key,
    required this.profileService,
    required this.authService,
  });

  @override
  State<AiTuViScreen> createState() => _AiTuViScreenState();
}

class _AiTuViScreenState extends State<AiTuViScreen> with SingleTickerProviderStateMixin {
  static const String notebookUrl =
      'https://notebook.google.com/notebook/0fed078e-657d-48fa-afc1-2b0401b7cf1c';

  late TabController _tabController;
  WebViewController? _controller;
  final TextEditingController _questionCtrl = TextEditingController();
  final ScrollController _chatScrollCtrl = ScrollController();

  bool _loadingWeb = true;
  int _progress = 0;
  bool _waitingReply = false;
  bool _showNotebookVoiceDock = true;
  bool _showReaderPanel = false;
  int _notebookVoiceMode = 0; // 0: Đặt câu hỏi, 1: Tạo nội dung
  final TextEditingController _notebookVoiceCtrl = TextEditingController();
  final List<_ChatMessage> _messages = [];
  List<String> _readerLines = [];
  final Map<int, GlobalKey> _readerLineKeys = {};
  int? _lastReaderSeg;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    widget.profileService.addListener(_onProfileChanged);
    widget.authService.addListener(_onProfileChanged);
    VoiceService.instance.addListener(_onReaderVoiceTick);
    _initWelcomeMessage();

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
              if (mounted) setState(() => _loadingWeb = true);
            },
            onPageFinished: (_) {
              if (mounted) setState(() => _loadingWeb = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(notebookUrl));
    } else {
      _loadingWeb = false;
    }
  }

  @override
  void dispose() {
    VoiceService.instance.removeListener(_onReaderVoiceTick);
    widget.profileService.removeListener(_onProfileChanged);
    widget.authService.removeListener(_onProfileChanged);
    _tabController.dispose();
    _questionCtrl.dispose();
    _notebookVoiceCtrl.dispose();
    _chatScrollCtrl.dispose();
    super.dispose();
  }

  void _onProfileChanged() {
    if (mounted) setState(() {});
  }

  void _initWelcomeMessage() {
    final identity = _identitySummary();
    _messages.add(
      _ChatMessage(
        id: 'welcome',
        isUser: false,
        text: identity != null
            ? 'Xin chào $identity!\n\nBạn có thể nhấn chọn các gợi ý dành riêng cho tuổi của bạn bên dưới, gõ câu hỏi, hoặc nhấn biểu tượng Micro để hỏi đáp bằng giọng nói với AI Tử Vi.'
            : 'Xin chào! Hãy cài đặt ngày sinh để AI Tử Vi cá nhân hóa toàn bộ gợi ý và luận giải theo đúng tuổi Can Chi của bạn, hoặc đặt câu hỏi ngay bên dưới.',
      ),
    );
  }

  String? _identitySummary() {
    final p = widget.profileService.profile;
    if (!p.isConfigured) return null;
    final l = LunarCalendarEngine.solarToLunar(p.birthDate!.day, p.birthDate!.month, p.birthDate!.year);
    final canChi = LunarCalendarEngine.canChiYear(l.year);
    final menh = LunarCalendarEngine.napAm(
      LunarCalendarEngine.yearCanIndex(l.year),
      LunarCalendarEngine.yearChiIndex(l.year),
    );
    final gender = p.isMale ? 'Nam' : 'Nữ';
    final namePrefix = p.name.isNotEmpty
        ? p.name
        : (widget.authService.isLoggedIn ? widget.authService.email.split('@').first : 'bạn');
    return '$namePrefix • Tuổi $canChi (${p.birthDate!.year}, $gender) • Mệnh $menh';
  }

  List<String> _buildPersonalizedPrompts() {
    final p = widget.profileService.profile;
    if (!p.isConfigured) {
      return const [
        'Tổng quan tử vi 12 con giáp năm 2026',
        'Cách xem lá số tử vi và cung Mệnh - Thân',
        'Cách hóa giải sao hạn Thái Bạch, La Hầu, Kế Đô',
        'Xem ngày tốt xấu khi khởi sự, khai trương',
      ];
    }

    final l = LunarCalendarEngine.solarToLunar(p.birthDate!.day, p.birthDate!.month, p.birthDate!.year);
    final canChi = LunarCalendarEngine.canChiYear(l.year);
    final menh = LunarCalendarEngine.napAm(
      LunarCalendarEngine.yearCanIndex(l.year),
      LunarCalendarEngine.yearChiIndex(l.year),
    );
    final gender = p.isMale ? 'Nam' : 'Nữ';
    final yearNow = DateTime.now().year;

    return [
      'Luận giải tử vi năm $yearNow cho tuổi $canChi ($gender, mệnh $menh)',
      'Tuổi $canChi năm $yearNow gặp sao gì chiếu mệnh và cách hóa giải?',
      'Tuổi $canChi hợp làm ăn, kết hôn với những tuổi nào?',
      'Hướng nhà, màu sắc và vật phẩm phong thủy vượng tài cho $canChi ($menh)',
      'Tạo bài tổng hợp vận trình 12 tháng năm $yearNow cho tuổi $canChi',
    ];
  }

  Future<String?> _extractLatestNotebookAnswer() async {
    if (_controller == null) return null;
    const js = '''
      (function() {
        try {
          var sel = window.getSelection ? window.getSelection().toString().trim() : '';
          if (sel.length > 20) return JSON.stringify({ text: sel });

          function collectNodes(root, out) {
            if (!root) return;
            var children = root.children || [];
            for (var i = 0; i < children.length; i++) {
              var el = children[i];
              var tag = (el.tagName || '').toLowerCase();
              if (tag === 'script' || tag === 'style' || tag === 'nav' || tag === 'header' || tag === 'textarea' || tag === 'input') continue;
              out.push(el);
              if (el.shadowRoot) collectNodes(el.shadowRoot, out);
              collectNodes(el, out);
            }
          }

          var all = [];
          collectNodes(document.body, all);

          var prioritySelectors = [
            'from-model-message',
            'model-response',
            'labs-tailwind-doc-viewer',
            'chat-message',
            'message-content'
          ];

          var candidates = [];
          for (var i = 0; i < all.length; i++) {
            var el = all[i];
            var tag = (el.tagName || '').toLowerCase();
            var cls = (typeof el.className === 'string') ? el.className.toLowerCase() : '';
            var role = (el.getAttribute && el.getAttribute('data-message-author-role')) || '';
            var isModel = role === 'model' ||
              prioritySelectors.indexOf(tag) >= 0 ||
              cls.indexOf('model-response') >= 0 ||
              cls.indexOf('from-model') >= 0 ||
              cls.indexOf('response-content') >= 0 ||
              cls.indexOf('message-text') >= 0 ||
              cls.indexOf('chat-message') >= 0 ||
              cls.indexOf('markdown') >= 0;
            if (isModel) {
              var t = (el.innerText || el.textContent || '').trim();
              if (t.length > 30) candidates.push(t);
            }
          }

          if (candidates.length > 0) {
            return JSON.stringify({ text: candidates[candidates.length - 1] });
          }

          // Fallback: scan visible paragraph/article blocks in the right/center area (skipping left source list & buttons)
          var blocks = [];
          for (var j = 0; j < all.length; j++) {
            var b = all[j];
            var bTag = (b.tagName || '').toLowerCase();
            if (bTag === 'p' || bTag === 'article' || bTag === 'li' || bTag === 'div') {
              if (b.children && b.children.length > 4) continue;
              var rect = b.getBoundingClientRect ? b.getBoundingClientRect() : null;
              if (rect && rect.height === 0) continue;
              var txt = (b.innerText || '').trim();
              if (txt.length > 45 && txt.indexOf('NotebookLM') !== 0) {
                blocks.push(txt);
              }
            }
          }

          if (blocks.length > 0) {
            var tail = blocks.slice(-5).join('\\n\\n');
            return JSON.stringify({ text: tail });
          }

          // Last resort: visible text of main
          var mainEl = document.querySelector('main') || document.body;
          var mainTxt = (mainEl.innerText || '').trim();
          return JSON.stringify({ text: mainTxt.length > 40 ? mainTxt : '' });
        } catch (e) {
          return JSON.stringify({ text: '' });
        }
      })();
    ''';
    try {
      final raw = await _controller!.runJavaScriptReturningResult(js);
      String s = raw.toString().trim();
      if (s.startsWith('"') && s.endsWith('"')) {
        s = jsonDecode(s) as String;
      }
      final map = jsonDecode(s) as Map<String, dynamic>;
      final text = (map['text'] as String? ?? '').trim();
      return text.isEmpty ? null : text;
    } catch (_) {
      return null;
    }
  }

  void _onReaderVoiceTick() {
    if (!mounted) return;
    final voice = VoiceService.instance;
    if (voice.activeSpeakId == 'notebook_web_answer' && voice.currentSegmentIndex != null) {
      final segIdx = voice.currentSegmentIndex!;
      if (segIdx != _lastReaderSeg) {
        _lastReaderSeg = segIdx;
        final keyCtx = _readerLineKeys[segIdx]?.currentContext;
        if (keyCtx != null) {
          Scrollable.ensureVisible(
            keyCtx,
            duration: const Duration(milliseconds: 300),
            alignment: 0.3,
          );
        }
      }
      setState(() {});
    } else if (_lastReaderSeg != null) {
      _lastReaderSeg = null;
      setState(() {});
    }
  }

  Future<void> _speakLatestNotebookWebAnswer() async {
    final voice = VoiceService.instance;
    if (voice.isSpeaking && voice.activeSpeakId == 'notebook_web_answer') {
      await voice.stopSpeaking();
      return;
    }

    final text = await _extractLatestNotebookAnswer();
    if (!mounted) return;
    if (text == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa tìm thấy câu trả lời từ NotebookLM để đọc.')),
      );
      return;
    }

    final segments = text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    setState(() {
      _readerLines = segments;
      _readerLineKeys.clear();
      _showReaderPanel = true;
    });
    await voice.speakSegments(segments, id: 'notebook_web_answer');
  }

  Future<void> _toggleReaderPanel() async {
    if (_showReaderPanel) {
      setState(() => _showReaderPanel = false);
      return;
    }
    final text = await _extractLatestNotebookAnswer();
    if (!mounted) return;
    if (text == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa có câu trả lời gần nhất trên NotebookLM.')),
      );
      return;
    }
    setState(() {
      _readerLines = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      _readerLineKeys.clear();
      _showReaderPanel = true;
    });
  }

  String _buildLocalPersonalizedFallback(String question) {
    final p = widget.profileService.profile;
    if (!p.isConfigured) {
      return 'Để nhận luận giải chi tiết từ kho tri thức NotebookLM, vui lòng chuyển sang tab "Sổ tay NotebookLM" để đăng nhập Google.\n\n'
          'Bạn cũng có thể nhấn "Cài đặt ngày sinh" ở phía trên để AI Tử Vi phân tích riêng theo tuổi Can Chi của bạn.';
    }

    final l = LunarCalendarEngine.solarToLunar(p.birthDate!.day, p.birthDate!.month, p.birthDate!.year);
    final canChi = LunarCalendarEngine.canChiYear(l.year);
    final yearNow = DateTime.now().year;
    final sao = LunarCalendarEngine.saoHanCuuDieu(l.year, yearNow, p.isMale);
    final huong = HcgFengShuiEngine.checkHuongNha(l.year, p.isMale);
    final tuoiNha = HcgFengShuiEngine.checkTuoiLamNha(l.year, yearNow, p.isMale);

    return 'Luận giải nhanh cho tuổi $canChi (${p.isMale ? "Nam" : "Nữ"}, sinh ${p.birthDate!.day}/${p.birthDate!.month}/${p.birthDate!.year}):\n\n'
        '• Bản mệnh: ${sao['menh']} (${sao['tuoiMu']})\n'
        '• Sao chiếu mệnh năm $yearNow: ${sao['sao']}\n'
        '• Hạn năm $yearNow: ${sao['han']}\n'
        '• Tuổi làm nhà $yearNow: ${tuoiNha.isFavorable ? "Thuận lợi" : "Chưa thuận (${tuoiNha.summaryReason})"}\n'
        '• Quái mệnh & Hướng tốt: ${huong.quai} (${huong.nhom}) — Hợp hướng ${huong.huongTot.map((e) => e['dir']).join(', ')}\n\n'
        'Mẹo: Để nhận phân tích chuyên sâu hơn từ tài liệu NotebookLM cho câu hỏi "$question", hãy đăng nhập Google tại tab "Sổ tay NotebookLM" kế bên.';
  }

  Future<void> _sendQuestion(String raw) async {
    final q = raw.trim();
    if (q.isEmpty || _waitingReply) return;

    _questionCtrl.clear();
    if (mounted) FocusScope.of(context).unfocus();

    setState(() {
      _messages.add(_ChatMessage(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        isUser: true,
        text: q,
      ));
      _waitingReply = true;
    });
    _scrollToBottom();

    String? notebookReply;
    if (_controller != null) {
      final beforeText = await _extractLatestNotebookAnswer();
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
        final sent = await _controller!.runJavaScriptReturningResult(js);
        if (sent.toString() == 'true') {
          for (int i = 0; i < 12; i++) {
            await Future.delayed(const Duration(milliseconds: 1300));
            final current = await _extractLatestNotebookAnswer();
            if (current != null && current != beforeText && current.length > 25) {
              notebookReply = current;
              break;
            }
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;
    final answer = notebookReply ?? _buildLocalPersonalizedFallback(q);
    setState(() {
      _waitingReply = false;
      _messages.add(_ChatMessage(
        id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
        isUser: false,
        text: answer,
      ));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollCtrl.hasClients) {
        _chatScrollCtrl.animateTo(
          _chatScrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFFFFD875), size: 20),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Tử Vi', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
                Text('Tương thích theo tuổi & NotebookLM', style: TextStyle(fontSize: 10.5, color: Colors.white70)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại NotebookLM',
            onPressed: () => _controller?.reload(),
          ),
          IconButton(
            icon: const Icon(Icons.open_in_new),
            tooltip: 'Mở NotebookLM ngoài trình duyệt',
            onPressed: () => launchUrl(Uri.parse(notebookUrl), mode: LaunchMode.externalApplication),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFFD875),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          tabs: const [
            Tab(icon: Icon(Icons.chat_rounded, size: 18), text: 'Hỏi đáp & Luận giải'),
            Tab(icon: Icon(Icons.menu_book_rounded, size: 18), text: 'Sổ tay NotebookLM'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildChatTab(),
          _buildNotebookWebTab(),
        ],
      ),
    );
  }

  Widget _buildChatTab() {
    final identity = _identitySummary();
    final prompts = _buildPersonalizedPrompts();

    return Column(
      children: [
        // Personalized Account & Can-Chi Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppTheme.blushPink,
            border: Border(bottom: BorderSide(color: AppTheme.blushBorder)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
                child: Icon(Icons.person, size: 18),
              ),
              const SizedBox(width: 10),
              if (_showReaderPanel && _readerLines.isNotEmpty)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF9),
              border: Border(bottom: BorderSide(color: AppTheme.goldAccent, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: AppTheme.creamSurface,
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, size: 15, color: AppTheme.primaryRed),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Câu trả lời gần nhất',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _showReaderPanel = false),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _readerLines.length,
                    itemBuilder: (ctx, i) {
                      final activeSeg = VoiceService.instance.activeSpeakId == 'notebook_web_answer'
                          ? VoiceService.instance.currentSegmentIndex
                          : null;
                      final isCurrent = activeSeg == i;
                      final key = _readerLineKeys.putIfAbsent(i, () => GlobalKey());
                      return AnimatedContainer(
                        key: key,
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFFFFF3C4) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: isCurrent
                              ? const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5))
                              : Border.all(color: AppTheme.borderGray),
                        ),
                        child: SelectableText(
                          _readerLines[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Expanded(
                child: Text(
                  identity ?? 'Chưa cài đặt ngày sinh — Nhấn để cá nhân hóa theo tuổi',
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                ),
              ),
              TextButton(
                onPressed: () => showBirthProfileDialog(context, widget.profileService),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryRed,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                child: Text(
                  identity != null ? 'Đổi tuổi' : 'Cài đặt',
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),

        // Chat Messages Area (Spacious, Easy to Read)
        if (_showReaderPanel && _readerLines.isNotEmpty)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF9),
              border: Border(bottom: BorderSide(color: AppTheme.goldAccent, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: AppTheme.creamSurface,
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, size: 15, color: AppTheme.primaryRed),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Câu trả lời gần nhất',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _showReaderPanel = false),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _readerLines.length,
                    itemBuilder: (ctx, i) {
                      final activeSeg = VoiceService.instance.activeSpeakId == 'notebook_web_answer'
                          ? VoiceService.instance.currentSegmentIndex
                          : null;
                      final isCurrent = activeSeg == i;
                      final key = _readerLineKeys.putIfAbsent(i, () => GlobalKey());
                      return AnimatedContainer(
                        key: key,
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFFFFF3C4) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: isCurrent
                              ? const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5))
                              : Border.all(color: AppTheme.borderGray),
                        ),
                        child: SelectableText(
                          _readerLines[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            controller: _chatScrollCtrl,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            itemCount: _messages.length + (_waitingReply ? 1 : 0),
            itemBuilder: (ctx, i) {
              if (_waitingReply && i == _messages.length) {
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.creamSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.4)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryRed)),
                        SizedBox(width: 10),
                        Text('AI Tử Vi đang luận giải...', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      ],
                    ),
                  ),
                );
              }

              final msg = _messages[i];
              if (msg.isUser) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12, left: 48),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed,
                      borderRadius: BorderRadius.circular(16).copyWith(bottomRight: const Radius.circular(4)),
                    ),
                    child: Text(
                      msg.text,
                      style: const TextStyle(color: Colors.white, fontSize: 14.5, height: 1.45, fontWeight: FontWeight.w500),
                    ),
                  ),
                );
              }

              return Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14, right: 20),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16).copyWith(bottomLeft: const Radius.circular(4)),
                    border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.45)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome, size: 15, color: AppTheme.primaryRed),
                              SizedBox(width: 5),
                              Text('AI Tử Vi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
                            ],
                          ),
                          VoiceReadButton(
                            speakId: msg.id,
                            compact: true,
                            label: 'Nghe đọc',
                            textBuilder: () => msg.text,
                          ),
                        ],
                      ),
                      const Divider(height: 14),
                      SelectableText(
                        msg.text,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.55,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Personalized Suggestion Chips
        Container(
          color: Colors.white,
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: prompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 6),
              itemBuilder: (ctx, i) => ActionChip(
                label: Text(prompts[i], style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                backgroundColor: AppTheme.blushPink,
                side: const BorderSide(color: AppTheme.blushBorder),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                onPressed: () => _sendQuestion(prompts[i]),
              ),
            ),
          ),
        ),

        // Voice + Text Input Bar
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
          child: Row(
            children: [
              if (_showReaderPanel && _readerLines.isNotEmpty)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF9),
              border: Border(bottom: BorderSide(color: AppTheme.goldAccent, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: AppTheme.creamSurface,
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, size: 15, color: AppTheme.primaryRed),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Câu trả lời gần nhất',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _showReaderPanel = false),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _readerLines.length,
                    itemBuilder: (ctx, i) {
                      final activeSeg = VoiceService.instance.activeSpeakId == 'notebook_web_answer'
                          ? VoiceService.instance.currentSegmentIndex
                          : null;
                      final isCurrent = activeSeg == i;
                      final key = _readerLineKeys.putIfAbsent(i, () => GlobalKey());
                      return AnimatedContainer(
                        key: key,
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFFFFF3C4) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: isCurrent
                              ? const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5))
                              : Border.all(color: AppTheme.borderGray),
                        ),
                        child: SelectableText(
                          _readerLines[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Expanded(
                child: TextField(
                  controller: _questionCtrl,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _sendQuestion,
                  decoration: InputDecoration(
                    hintText: 'Nhập hoặc nói câu hỏi Tử Vi...',
                    suffixIcon: VoiceInputButton(controller: _questionCtrl, tooltip: 'Hỏi bằng giọng nói'),
                    filled: true,
                    fillColor: const Color(0xFFFFFDF9),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppTheme.borderGray),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 22,
                backgroundColor: AppTheme.primaryRed,
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                  onPressed: () => _sendQuestion(_questionCtrl.text),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _injectPromptToNotebookWeb(String raw) async {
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
        _notebookVoiceCtrl.clear();
        if (mounted) FocusScope.of(context).unfocus();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vui lòng đăng nhập Google và mở khung chat NotebookLM bên dưới.')),
        );
      }
    } catch (_) {}
  }

  Future<void> _visualizeNotebookAnswer() async {
    final text = await _extractLatestNotebookAnswer();
    if (!mounted) return;
    if (text == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Chưa có câu trả lời trên NotebookLM để trực quan hóa.')),
      );
      return;
    }

    final lines = text.split('\n').where((l) => l.trim().isNotEmpty).toList();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        minChildSize: 0.45,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppTheme.borderGray, borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppTheme.primaryRed),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Trực quan hóa nội dung NotebookLM',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  VoiceReadButton(
                    speakId: 'notebook_visual_card',
                    compact: true,
                    label: 'Nghe AI đọc',
                    segmentsBuilder: () => lines,
                  ),
                ],
              ),
            ),
            const Divider(),
            if (_showReaderPanel && _readerLines.isNotEmpty)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF9),
              border: Border(bottom: BorderSide(color: AppTheme.goldAccent, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: AppTheme.creamSurface,
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, size: 15, color: AppTheme.primaryRed),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Câu trả lời gần nhất',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _showReaderPanel = false),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _readerLines.length,
                    itemBuilder: (ctx, i) {
                      final activeSeg = VoiceService.instance.activeSpeakId == 'notebook_web_answer'
                          ? VoiceService.instance.currentSegmentIndex
                          : null;
                      final isCurrent = activeSeg == i;
                      final key = _readerLineKeys.putIfAbsent(i, () => GlobalKey());
                      return AnimatedContainer(
                        key: key,
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFFFFF3C4) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: isCurrent
                              ? const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5))
                              : Border.all(color: AppTheme.borderGray),
                        ),
                        child: SelectableText(
                          _readerLines[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(16),
                itemCount: lines.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (ctx, i) {
                  final line = lines[i].trim();
                  final isHeading = line.endsWith(':') || line.startsWith('#') || (line.length < 60 && i == 0);
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isHeading ? AppTheme.blushPink : const Color(0xFFFFFDF9),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isHeading ? AppTheme.blushBorder : AppTheme.borderGray),
                    ),
                    child: SelectableText(
                      line.replaceAll(RegExp(r'^#+\s*'), ''),
                      style: TextStyle(
                        fontSize: isHeading ? 15 : 14.5,
                        fontWeight: isHeading ? FontWeight.w800 : FontWeight.w500,
                        color: isHeading ? AppTheme.primaryRed : AppTheme.textDark,
                        height: 1.5,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotebookWebTab() {
    final prompts = _buildPersonalizedPrompts();
    return Column(
      children: [
        // Dedicated Voice-to-NotebookLM Control Dock
        Container(
          color: AppTheme.blushPink,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.mic, color: AppTheme.primaryRed, size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Khu vực Giọng nói → NotebookLM',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                ),
              ),
              IconButton(
                onPressed: () => showVoiceSettingsDialog(context),
                icon: const Icon(Icons.tune, size: 19, color: AppTheme.textDark),
                tooltip: 'Tinh chỉnh giọng đọc',
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                onPressed: _toggleReaderPanel,
                icon: Icon(
                  _showReaderPanel ? Icons.article : Icons.article_outlined,
                  size: 20,
                  color: _showReaderPanel ? AppTheme.primaryRed : AppTheme.textDark,
                ),
                tooltip: 'Ẩn/hiện khung đọc câu trả lời gần nhất',
                visualDensity: VisualDensity.compact,
              ),
              AnimatedBuilder(
                animation: VoiceService.instance,
                builder: (ctx, _) {
                  final speaking = VoiceService.instance.isSpeaking &&
                      VoiceService.instance.activeSpeakId == 'notebook_web_answer';
                  return InkWell(
                    onTap: _speakLatestNotebookWebAnswer,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: speaking ? AppTheme.textDark : AppTheme.primaryRed,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            speaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            speaking ? 'Dừng' : 'Nghe AI',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(_showNotebookVoiceDock ? Icons.expand_less : Icons.expand_more, size: 20),
                onPressed: () => setState(() => _showNotebookVoiceDock = !_showNotebookVoiceDock),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
        if (_showNotebookVoiceDock)
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Đặt câu hỏi', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                      selected: _notebookVoiceMode == 0,
                      selectedColor: AppTheme.blushPink,
                      onSelected: (_) => setState(() => _notebookVoiceMode = 0),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Tạo nội dung', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                      selected: _notebookVoiceMode == 1,
                      selectedColor: AppTheme.blushPink,
                      onSelected: (_) => setState(() => _notebookVoiceMode = 1),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    if (_showReaderPanel && _readerLines.isNotEmpty)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF9),
              border: Border(bottom: BorderSide(color: AppTheme.goldAccent, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: AppTheme.creamSurface,
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, size: 15, color: AppTheme.primaryRed),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Câu trả lời gần nhất',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _showReaderPanel = false),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _readerLines.length,
                    itemBuilder: (ctx, i) {
                      final activeSeg = VoiceService.instance.activeSpeakId == 'notebook_web_answer'
                          ? VoiceService.instance.currentSegmentIndex
                          : null;
                      final isCurrent = activeSeg == i;
                      final key = _readerLineKeys.putIfAbsent(i, () => GlobalKey());
                      return AnimatedContainer(
                        key: key,
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFFFFF3C4) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: isCurrent
                              ? const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5))
                              : Border.all(color: AppTheme.borderGray),
                        ),
                        child: SelectableText(
                          _readerLines[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Expanded(
                      child: TextField(
                        controller: _notebookVoiceCtrl,
                        minLines: 1,
                        maxLines: 2,
                        onSubmitted: _injectPromptToNotebookWeb,
                        decoration: InputDecoration(
                          hintText: _notebookVoiceMode == 0
                              ? 'Nói câu hỏi để chuyển vào NotebookLM...'
                              : 'Nói yêu cầu tạo nội dung (Podcast, Tóm tắt, FAQ)...',
                          hintStyle: const TextStyle(fontSize: 12),
                          suffixIcon: VoiceInputButton(controller: _notebookVoiceCtrl),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.primaryRed,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () => _injectPromptToNotebookWeb(_notebookVoiceCtrl.text),
                      child: const Text('Chuyển vào', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: prompts.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (ctx, i) => ActionChip(
                      label: Text(prompts[i], style: const TextStyle(fontSize: 11)),
                      backgroundColor: AppTheme.creamSurface,
                      side: BorderSide.none,
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        _notebookVoiceCtrl.text = prompts[i];
                        _injectPromptToNotebookWeb(prompts[i]);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (_loadingWeb)
          LinearProgressIndicator(
            value: _progress > 0 ? _progress / 100.0 : null,
            color: AppTheme.goldAccent,
            backgroundColor: AppTheme.blushPink,
            minHeight: 3,
          ),
        if (_showReaderPanel && _readerLines.isNotEmpty)
          Container(
            height: 220,
            decoration: const BoxDecoration(
              color: Color(0xFFFFFDF9),
              border: Border(bottom: BorderSide(color: AppTheme.goldAccent, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: AppTheme.creamSurface,
                  child: Row(
                    children: [
                      const Icon(Icons.record_voice_over, size: 15, color: AppTheme.primaryRed),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Câu trả lời gần nhất',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(() => _showReaderPanel = false),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(10),
                    itemCount: _readerLines.length,
                    itemBuilder: (ctx, i) {
                      final activeSeg = VoiceService.instance.activeSpeakId == 'notebook_web_answer'
                          ? VoiceService.instance.currentSegmentIndex
                          : null;
                      final isCurrent = activeSeg == i;
                      final key = _readerLineKeys.putIfAbsent(i, () => GlobalKey());
                      return AnimatedContainer(
                        key: key,
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFFFFF3C4) : Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: isCurrent
                              ? const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5))
                              : Border.all(color: AppTheme.borderGray),
                        ),
                        child: SelectableText(
                          _readerLines[i],
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                            color: AppTheme.textDark,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              _controller != null
                  ? WebViewWidget(
                      controller: _controller!,
                      gestureRecognizers: {
                        Factory<VerticalDragGestureRecognizer>(
                          () => VerticalDragGestureRecognizer(),
                        ),
                      },
                    )
                  : const Center(
                      child: Text(
                        'NotebookLM AI Tử Vi sẵn sàng trên thiết bị Android.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    ),
              Positioned(
                right: 14,
                bottom: 16,
                child: AnimatedBuilder(
                  animation: VoiceService.instance,
                  builder: (ctx, _) {
                    final speaking = VoiceService.instance.isSpeaking &&
                        VoiceService.instance.activeSpeakId == 'notebook_web_answer';
                    return FloatingActionButton.extended(
                      heroTag: 'notebook_voice_fab',
                      backgroundColor: speaking ? AppTheme.textDark : AppTheme.primaryRed,
                      foregroundColor: Colors.white,
                      onPressed: _speakLatestNotebookWebAnswer,
                      icon: Icon(speaking ? Icons.stop_rounded : Icons.record_voice_over),
                      label: Text(
                        speaking ? 'Dừng đọc AI' : 'Đọc câu trả lời',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
