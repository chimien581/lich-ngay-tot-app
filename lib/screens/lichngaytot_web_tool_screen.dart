import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../core/theme.dart';
import '../services/voice_service.dart';

class LichNgayTotWebToolScreen extends StatefulWidget {
  final String title;
  final String path;

  const LichNgayTotWebToolScreen({
    super.key,
    required this.title,
    required this.path,
  });

  @override
  State<LichNgayTotWebToolScreen> createState() => _LichNgayTotWebToolScreenState();
}

class _LichNgayTotWebToolScreenState extends State<LichNgayTotWebToolScreen> {
  WebViewController? _controller;
  bool _loading = true;
  int _progress = 0;

  String get _fullUrl => widget.path.startsWith('http')
      ? widget.path
      : 'https://lichngaytot.com${widget.path}';

  String get _speakId => 'lnt_tool_${widget.path}';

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
            onPageFinished: (_) async {
              await _injectCleanLayout();
              if (mounted) setState(() => _loading = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(_fullUrl));
    } else {
      _loading = false;
    }
  }

  Future<void> _injectCleanLayout() async {
    if (_controller == null) return;
    const js = '''
      (function() {
        var style = document.createElement('style');
        style.innerHTML = 'header, .header, footer, .footer, .advbox, [class*="MiddleContent"], .fb-comments, .btn-top, .top-menu, .nav-menu { display: none !important; } body { padding-top: 4px !important; background: #fff !important; } .content-left, .main-content { width: 100% !important; max-width: 100% !important; padding: 8px !important; }';
        document.head.appendChild(style);
      })();
    ''';
    try {
      await _controller!.runJavaScript(js);
    } catch (_) {}
  }

  Future<void> _readPageContent() async {
    if (_controller == null) return;
    final voice = VoiceService.instance;
    if (voice.isSpeaking && voice.activeSpeakId == _speakId) {
      await voice.stopSpeaking();
      return;
    }

    const js = '''
      (function() {
        var el = document.querySelector('.box-result, .content-left, .article, .entry, main');
        if (!el) return '';
        return (el.innerText || '').trim();
      })();
    ''';
    try {
      final raw = await _controller!.runJavaScriptReturningResult(js);
      String text = raw.toString();
      if (text.startsWith('"') && text.endsWith('"')) {
        text = jsonDecode(text) as String;
      }
      text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (text.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chưa có nội dung kết quả để đọc.')),
          );
        }
        return;
      }
      await voice.speak(text, id: _speakId);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const Text('Nguồn gốc: lichngaytot.com', style: TextStyle(fontSize: 10.5, color: Colors.white70)),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: VoiceService.instance,
            builder: (ctx, _) {
              final speaking = VoiceService.instance.isSpeaking &&
                  VoiceService.instance.activeSpeakId == _speakId;
              return IconButton(
                onPressed: _readPageContent,
                icon: Icon(speaking ? Icons.stop_circle : Icons.volume_up),
                tooltip: speaking ? 'Dừng đọc' : 'Nghe AI đọc kết quả',
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller?.reload(),
            tooltip: 'Tải lại',
          ),
        ],
      ),
      body: Column(
        children: [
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
                    child: Text('Công cụ Tử Vi lichngaytot.com sẵn sàng trên thiết bị Android.'),
                  ),
          ),
        ],
      ),
    );
  }
}
