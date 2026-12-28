import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../core/hcg_feng_shui.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../services/voice_service.dart';
import '../widgets/article_card.dart';
import '../widgets/bat_quai_compass.dart';
import '../widgets/hcg_loban_ruler.dart';
import 'article_detail_screen.dart';

class PhongThuyScreen extends StatefulWidget {
  final UserProfileService profileService;

  const PhongThuyScreen({super.key, required this.profileService});

  @override
  State<PhongThuyScreen> createState() => _PhongThuyScreenState();
}

class _PhongThuyScreenState extends State<PhongThuyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 1. Thước Lỗ Ban Online (HCG)
  double _mmValue = 1080; // 108.0 cm default
  late final TextEditingController _mmCtrl;

  // 2. Xem Tuổi Làm Nhà (HCG)
  int _buildBirthYear = 1990;
  int _buildTargetYear = 2026;
  bool _buildMale = true;
  TuoiLamNhaResult? _tuoiResult;

  // 3. Xem Hướng Xây Nhà (HCG)
  int _houseBirthYear = 1990;
  bool _houseMale = true;

  // 4. Kiến thức
  List<ArticleItem> _articles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _mmCtrl = TextEditingController(text: _mmValue.round().toString());
    final p = widget.profileService.profile;
    if (p.isConfigured) {
      _buildBirthYear = p.birthDate!.year.clamp(1950, 2016);
      _buildMale = p.isMale;
      _houseBirthYear = p.birthDate!.year.clamp(1950, 2016);
      _houseMale = p.isMale;
    }
    _tuoiResult = HcgFengShuiEngine.checkTuoiLamNha(_buildBirthYear, _buildTargetYear, _buildMale);
    _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mmCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadArticles() async {
    final items = await LichNgayTotService.fetchCategoryArticles(
      '/phong-thuy.html',
      categoryName: 'Phong Thủy',
    );
    if (mounted) {
      setState(() {
        _articles = items;
        _loading = false;
      });
    }
  }

  void _updateMm(double val) {
    final clamped = val.clamp(100.0, 5000.0);
    setState(() {
      _mmValue = clamped;
      _mmCtrl.text = clamped.round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phong Thủy & Xây Dựng'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'Thước Lỗ Ban'),
            Tab(text: 'Tuổi Làm Nhà'),
            Tab(text: 'Hướng Xây Nhà'),
            Tab(text: 'Thần Số Học'),
            Tab(text: 'Kiến Thức'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoBanTab(),
          _buildTuoiLamNhaTab(),
          _buildHuongNhaTab(),
          _buildThanSoTab(),
          _buildArticlesTab(),
        ],
      ),
    );
  }

  Widget _buildLoBanTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: const [
        HcgLoBanRulerWidget(initialMm: 1080),
      ],
    );
  }

  Widget _buildTuoiLamNhaTab() {
    final res = _tuoiResult!;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Form Card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGray),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xem Tuổi Làm Nhà (Chuẩn Kiến Trúc HCG)',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
              ),
              const SizedBox(height: 4),
              const Text(
                'Kiểm tra Hoang Ốc, Kim Lâu, Thái Bạch, Tam Tai, Can Chi & gợi ý tuổi mượn.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _buildBirthYear,
                      decoration: const InputDecoration(labelText: 'Năm sinh gia chủ', border: OutlineInputBorder()),
                      items: List.generate(67, (i) => 2016 - i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _buildBirthYear = v ?? 1990),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _buildTargetYear,
                      decoration: const InputDecoration(labelText: 'Năm làm nhà', border: OutlineInputBorder()),
                      items: List.generate(17, (i) => 2025 + i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _buildTargetYear = v ?? 2026),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text('Giới tính:', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('Nam'),
                    selected: _buildMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _buildMale = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Nữ'),
                    selected: !_buildMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _buildMale = false),
                  ),
                  const Spacer(),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.goldAccent),
                    onPressed: () {
                      setState(() {
                        _tuoiResult = HcgFengShuiEngine.checkTuoiLamNha(
                          _buildBirthYear,
                          _buildTargetYear,
                          _buildMale,
                        );
                      });
                    },
                    child: const Text('Xem kết quả', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Conclusion Banner (HCG style)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: res.isFavorable ? AppTheme.goodGreen : const Color(0xFF1F1F1F),
            borderRadius: BorderRadius.circular(12),
            border: res.isFavorable
                ? null
                : const Border(left: BorderSide(color: AppTheme.goldAccent, width: 5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kết luận cho năm ${res.buildYear}',
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                res.isFavorable ? 'THUẬN ĐỂ CÂN NHẮC LÀM NHÀ' : 'CHƯA THUẬN - NÊN XEM MƯỢN TUỔI',
                style: const TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(res.summaryReason, style: const TextStyle(color: Colors.white, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2-Column Summary Cards
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _summaryBox(
                'GIA CHỦ',
                [
                  '${res.ownerCanChi} (${res.birthYear})',
                  'Giới tính: ${res.isMale ? "Nam" : "Nữ"}',
                  'Tuổi mụ: ${res.ownerTuoiMu}',
                  'Cung mệnh: ${res.ownerQuai}',
                  'Nạp âm: ${res.ownerNapAm}',
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryBox(
                'NĂM LÀM NHÀ',
                [
                  '${res.buildCanChi} (${res.buildYear})',
                  'Nạp âm: ${res.buildNapAm}',
                  'Ngũ hành: ${res.buildNguHanh}',
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 4 Check Cards: Hoang Ốc, Kim Lâu, Thái Bạch, Tam Tai
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.75,
          children: [
            _checkCard(res.hoangOc),
            _checkCard(res.kimLau),
            _checkCard(res.thaiBach),
            _checkCard(res.tamTai),
          ],
        ),
        const SizedBox(height: 12),

        // Quan hệ gia chủ <-> năm làm nhà
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGray),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Quan hệ gia chủ ↔ năm làm nhà', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const Divider(height: 14),
              _relRow('Thiên Can', res.canRelation, res.canRelGood),
              _relRow('Địa Chi', res.chiRelation, res.chiRelGood),
              _relRow('Ngũ hành nạp âm', res.nguHanhRelation, true),
            ],
          ),
        ),

        // Gợi ý mượn tuổi (if unfavorable)
        if (!res.isFavorable && res.borrowSuggestions.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.blushPink,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.blushBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gợi ý các tuổi có thể mượn làm nhà',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: AppTheme.primaryRed),
                ),
                const SizedBox(height: 4),
                Text(
                  'Các tuổi từ 30 trở lên không phạm Hoang Ốc, Kim Lâu, Thái Bạch, Tam Tai năm ${res.buildYear}.',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 10),
                ...res.borrowSuggestions.map(
                  (s) => Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: Colors.white,
                          radius: 18,
                          child: Text('${s.birthYear % 100}'.padLeft(2, '0'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${s.birthYear} (${s.canChi}) • ${s.tuoiMu} tuổi mụ',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                              ),
                              Text(
                                'Với gia chủ: ${s.chiWithOwner} • Với năm xây: ${s.chiWithYear} • ${s.napAm}',
                                style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _summaryBox(String title, List<String> lines) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
          const SizedBox(height: 6),
          ...lines.map((l) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(l, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
              )),
        ],
      ),
    );
  }

  Widget _checkCard(CheckStatus st) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border(
          top: BorderSide(color: st.isGood ? AppTheme.goodGreen : AppTheme.primaryRed, width: 3),
          left: const BorderSide(color: AppTheme.borderGray),
          right: const BorderSide(color: AppTheme.borderGray),
          bottom: const BorderSide(color: AppTheme.borderGray),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(st.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: st.isGood ? AppTheme.goodBg : AppTheme.badBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  st.isGood ? 'TỐT' : 'PHẠM',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: st.isGood ? AppTheme.goodGreen : AppTheme.primaryRed,
                  ),
                ),
              ),
            ],
          ),
          Text(
            st.detail,
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _relRow(String label, String value, bool good) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: good ? AppTheme.goodGreen : AppTheme.primaryRed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHuongNhaTab() {
    final res = HcgFengShuiEngine.checkHuongNha(_houseBirthYear, _houseMale);
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGray),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tra Cứu Hướng Xây Nhà (Chuẩn HCG)', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _houseBirthYear,
                decoration: const InputDecoration(labelText: 'Năm sinh gia chủ', border: OutlineInputBorder()),
                items: List.generate(70, (i) => 1950 + i)
                    .map((y) => DropdownMenuItem(value: y, child: Text('$y (${LunarCalendarEngine.canChiYear(y)})')))
                    .toList(),
                onChanged: (v) => setState(() => _houseBirthYear = v ?? 1990),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(label: const Text('Nam'), selected: _houseMale, selectedColor: AppTheme.blushPink, onSelected: (_) => setState(() => _houseMale = true)),
                  const SizedBox(width: 8),
                  ChoiceChip(label: const Text('Nữ'), selected: !_houseMale, selectedColor: AppTheme.blushPink, onSelected: (_) => setState(() => _houseMale = false)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Interactive 360° Bát Quái Compass
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGray),
          ),
          child: Column(
            children: [
              const Text('La Bàn Bát Quái Tương Tác (Xoay xem thủ công)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              const SizedBox(height: 10),
              BatQuaiCompass(directionByName: res.directionByName),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // HCG Detailed Placement Guidance
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppTheme.creamSurface, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quẻ mệnh: ${res.quai} thuộc ${res.nhom}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
              Text('Ngũ hành: ${res.napAm} (${res.canChi})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const Divider(height: 16),
              const Text('Bố trí phòng ốc hợp phong thủy:', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('• Cửa nhà, bàn thờ, phòng ngủ, phòng khách: ${res.doorAltarAdvice}', style: const TextStyle(fontSize: 12.5, height: 1.4)),
              const SizedBox(height: 4),
              Text('• Bể cá, đường nước, cầu thang, phòng tắm: ${res.waterStairsAdvice}', style: const TextStyle(fontSize: 12.5, height: 1.4)),
              const SizedBox(height: 4),
              Text('• Nhà bếp, nhà vệ sinh, ống thông hơi: ${res.kitchenWcAdvice}', style: const TextStyle(fontSize: 12.5, height: 1.4)),
              const Divider(height: 16),
              const Text('4 Hướng Tốt:', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.goodGreen)),
              const SizedBox(height: 4),
              ...res.huongTot.map((h) => Text('• ${h['dir']} (${h['type']}): ${h['desc']}', style: const TextStyle(fontSize: 12.5, height: 1.35))),
              const SizedBox(height: 10),
              const Text('4 Hướng Xấu (Nên tránh):', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.badOrange)),
              const SizedBox(height: 4),
              ...res.huongXau.map((h) => Text('• ${h['dir']} (${h['type']}): ${h['desc']}', style: const TextStyle(fontSize: 12.5, height: 1.35))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThanSoTab() {
    return const _OriginalThanSoHocView();
  }

  Widget _buildArticlesTab() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(14),
      itemCount: _articles.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) => ArticleCard(
        article: _articles[i],
        onTap: () => Navigator.push(
          ctx,
          MaterialPageRoute(builder: (_) => ArticleDetailScreen(article: _articles[i])),
        ),
      ),
    );
  }
}

class _OriginalThanSoHocView extends StatefulWidget {
  const _OriginalThanSoHocView();

  @override
  State<_OriginalThanSoHocView> createState() => _OriginalThanSoHocViewState();
}

class _OriginalThanSoHocViewState extends State<_OriginalThanSoHocView> {
  static const String _url = 'https://lichngaytot.com/tra-cuu-than-so-hoc.html';
  WebViewController? _controller;
  bool _loading = true;
  int _progress = 0;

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
              await _cleanPage();
              if (mounted) setState(() => _loading = false);
            },
          ),
        )
        ..loadRequest(Uri.parse(_url));
    } else {
      _loading = false;
    }
  }

  Future<void> _cleanPage() async {
    if (_controller == null) return;
    const js = '''
      (function() {
        var css = `
          header, .header, footer, .footer, .top-menu, .nav-menu, .breadcrumb,
          .advbox, [class*="adv"], [id*="adv"], [class*="ads"], [id*="ads"],
          [class*="MiddleContent"], ins.adsbygoogle, [data-ad-client],
          iframe[src*="ads"], iframe[src*="doubleclick"], iframe[src*="googlesyndication"],
          .fb-comments, .social-share, .sidebar, .content-right, .btn-top, .box-app {
            display: none !important;
          }
          html, body {
            padding: 4px !important;
            margin: 0 !important;
            background: #FFFDF9 !important;
            overflow-y: auto !important;
            overflow-x: hidden !important;
            height: auto !important;
            -webkit-overflow-scrolling: touch !important;
            touch-action: pan-y !important;
          }
          .main-content, .content-left, .container { width: 100% !important; max-width: 100% !important; padding: 4px !important; }
        `;
        var style = document.getElementById('tsh-clean-style');
        if (!style) {
          style = document.createElement('style');
          style.id = 'tsh-clean-style';
          style.innerHTML = css;
          document.head.appendChild(style);
        }
        function purge() {
          document.querySelectorAll('ins.adsbygoogle, .advbox, [class*="MiddleContent"], .content-right, .sidebar').forEach(function(e){ e.remove(); });
        }
        purge();
        if (!window._tshObs) {
          window._tshObs = new MutationObserver(purge);
          window._tshObs.observe(document.body, { childList: true, subtree: true });
        }
      })();
    ''';
    try {
      await _controller!.runJavaScript(js);
    } catch (_) {}
  }

  Future<void> _readResult() async {
    if (_controller == null) return;
    final voice = VoiceService.instance;
    if (voice.isSpeaking && voice.activeSpeakId == 'than_so_web') {
      await voice.stopSpeaking();
      return;
    }

    const js = '''
      (function() {
        var el = document.querySelector('.box-result') || document.querySelector('.main-content');
        return el ? (el.innerText || '').trim() : '';
      })();
    ''';
    try {
      final raw = await _controller!.runJavaScriptReturningResult(js);
      String text = raw.toString();
      if (text.startsWith('"') && text.endsWith('"')) {
        text = jsonDecode(text) as String;
      }
      text = text.trim();
      if (text.isEmpty) return;
      final segments = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      await voice.speakSegments(segments, id: 'than_so_web');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: AppTheme.blushPink,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              const Icon(Icons.verified, color: AppTheme.primaryRed, size: 17),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Nguyên bản lichngaytot.com/tra-cuu-than-so-hoc.html',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppTheme.textDark),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AnimatedBuilder(
                animation: VoiceService.instance,
                builder: (ctx, _) {
                  final speaking = VoiceService.instance.isSpeaking &&
                      VoiceService.instance.activeSpeakId == 'than_so_web';
                  return InkWell(
                    onTap: _readResult,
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
                          Icon(speaking ? Icons.stop_rounded : Icons.volume_up_rounded, size: 14, color: Colors.white),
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
                icon: const Icon(Icons.refresh, size: 19),
                onPressed: () => _controller?.reload(),
                visualDensity: VisualDensity.compact,
                tooltip: 'Tải lại',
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
              ? WebViewWidget(
                  controller: _controller!,
                  gestureRecognizers: {
                    Factory<VerticalDragGestureRecognizer>(
                      () => VerticalDragGestureRecognizer(),
                    ),
                  },
                )
              : const Center(
                  child: Text('Thần Số Học nguyên bản lichngaytot.com sẵn sàng trên Android.'),
                ),
        ),
      ],
    );
  }
}
