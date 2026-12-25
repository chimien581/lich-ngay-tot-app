import 'package:flutter/material.dart';
import '../core/hcg_feng_shui.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/article_card.dart';
import '../widgets/bat_quai_compass.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/voice_read_button.dart';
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

  // 4. Thần Số Học (lichngaytot.com/tra-cuu-than-so-hoc.html)
  final _numNameCtrl = TextEditingController();
  final _numNickCtrl = TextEditingController();
  final _partnerNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _numMale = true;
  DateTime _numBirthDate = DateTime(1996, 12, 24);
  bool _checkCouple = false;
  DateTime _partnerBirthDate = DateTime(1996, 1, 1);
  bool _checkPhone = false;
  bool _loadingNum = false;
  NumerologyReport? _numReport;

  // 5. Kiến thức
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
      _numNameCtrl.text = p.name;
      _numBirthDate = p.birthDate!;
      _numMale = p.isMale;
    }
    _tuoiResult = HcgFengShuiEngine.checkTuoiLamNha(_buildBirthYear, _buildTargetYear, _buildMale);
    _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mmCtrl.dispose();
    _numNameCtrl.dispose();
    _numNickCtrl.dispose();
    _partnerNameCtrl.dispose();
    _phoneCtrl.dispose();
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
    final readings = HcgFengShuiEngine.evaluateLoBan(_mmValue);
    final cmStr = (_mmValue / 10).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // HCG Header + mm input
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
                'Thước Lỗ Ban Online (3 Thước Đồng Bộ)',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
              ),
              const SizedBox(height: 4),
              const Text(
                'Nhập số đo (mm) hoặc kéo thanh thước để tra đồng thời 52.2cm, 42.9cm và 38.8cm.',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mmCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Nhập số đo (mm)',
                        suffixText: 'mm ($cmStr cm)',
                        suffixIcon: VoiceInputButton(
                          controller: _mmCtrl,
                          onRecognized: (v) {
                            final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
                            final parsed = double.tryParse(digits);
                            if (parsed != null) _updateMm(parsed);
                          },
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      onSubmitted: (v) {
                        final parsed = double.tryParse(v.trim());
                        if (parsed != null) _updateMm(parsed);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                    onPressed: () {
                      final parsed = double.tryParse(_mmCtrl.text.trim());
                      if (parsed != null) _updateMm(parsed);
                    },
                    child: const Text('Tra cứu'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Slider(
                value: _mmValue,
                min: 100,
                max: 5000,
                divisions: 490,
                activeColor: AppTheme.primaryRed,
                label: '$cmStr cm',
                onChanged: _updateMm,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton(onPressed: () => _updateMm(_mmValue - 10), child: const Text('- 1 cm')),
                  OutlinedButton(onPressed: () => _updateMm(_mmValue - 1), child: const Text('- 1 mm')),
                  OutlinedButton(onPressed: () => _updateMm(_mmValue + 1), child: const Text('+ 1 mm')),
                  OutlinedButton(onPressed: () => _updateMm(_mmValue + 10), child: const Text('+ 1 cm')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3 Synchronized Ruler Interpretation Cards (HCG style)
        ...readings.map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: r.isGood ? AppTheme.blushPink : const Color(0xFFF6F6F6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: r.isGood ? AppTheme.primaryRed.withValues(alpha: 0.45) : AppTheme.borderGray,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        r.rulerTitle,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppTheme.textDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: r.isGood ? AppTheme.primaryRed : AppTheme.textDark,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        r.isGood ? 'TỐT' : 'XẤU',
                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 13.5, color: AppTheme.textDark, height: 1.4),
                    children: [
                      TextSpan(text: 'Độ dài $cmStr cm thuộc Cung '),
                      TextSpan(
                        text: r.cungNho.toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: r.isGood ? AppTheme.primaryRed : AppTheme.textDark,
                        ),
                      ),
                      TextSpan(text: ' nằm trong khoảng '),
                      TextSpan(
                        text: '${r.cungLon.toUpperCase()} - ${r.isGood ? "TỐT" : "XẤU"}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: r.isGood ? AppTheme.primaryRed : AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(r.description, style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted)),
              ],
            ),
          ),
        ),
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

  Future<void> _lookupThanSoHoc() async {
    final name = _numNameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập họ tên khai sinh (*).')),
      );
      return;
    }
    setState(() => _loadingNum = true);
    final webReport = await LichNgayTotService.fetchThanSoHoc(
      fullName: name,
      nickName: _numNickCtrl.text,
      isMale: _numMale,
      birthDate: _numBirthDate,
      checkCouple: _checkCouple,
      partnerName: _partnerNameCtrl.text,
      partnerBirthDate: _partnerBirthDate,
      checkPhone: _checkPhone,
      phoneNumbers: _phoneCtrl.text,
    );

    if (!mounted) return;
    if (webReport != null) {
      setState(() {
        _numReport = webReport;
        _loadingNum = false;
      });
    } else {
      final fallback = LunarCalendarEngine.thanSoHoc(name, _numBirthDate);
      setState(() {
        _numReport = NumerologyReport(
          fullName: 'Họ và tên: $name',
          birthDateText: 'Ngày sinh: ${_numBirthDate.day}/${_numBirthDate.month}/${_numBirthDate.year}',
          mainNumber: '${fallback['soChuDao']}',
          indices: [
            NumerologyIndex(label: 'Sứ mệnh', value: '${fallback['suMenh']}'),
            NumerologyIndex(label: 'Linh hồn', value: '${fallback['linhHon']}'),
            NumerologyIndex(label: 'Nhân cách', value: '${fallback['nhanCach']}'),
            NumerologyIndex(label: 'Ngày sinh', value: '${fallback['ngaySinh']}'),
          ],
          blocks: const [
            ArticleBlock(
              type: ArticleBlockType.paragraph,
              content: 'Đang hiển thị kết quả tính toán ngoại tuyến. Kết nối mạng để tải đầy đủ 20 mục luận giải chi tiết từ lichngaytot.com.',
            ),
          ],
          isFromWeb: false,
        );
        _loadingNum = false;
      });
    }
  }

  Widget _buildThanSoTab() {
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
              const Text(
                'Thần Số Học Online (Nguồn: lichngaytot.com)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _numNameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nhập họ tên khai sinh *',
                  suffixIcon: VoiceInputButton(controller: _numNameCtrl),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _numNickCtrl,
                decoration: InputDecoration(
                  labelText: 'Nhập tên thường dùng (nếu có)',
                  suffixIcon: VoiceInputButton(controller: _numNickCtrl),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cake, color: AppTheme.primaryRed, size: 18),
                      label: Text(
                        '${_numBirthDate.day}/${_numBirthDate.month}/${_numBirthDate.year}',
                        style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _numBirthDate,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setState(() => _numBirthDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Nam'),
                    selected: _numMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _numMale = true),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: const Text('Nữ'),
                    selected: !_numMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _numMale = false),
                  ),
                ],
              ),
              CheckboxListTile(
                title: const Text('Xem tương hợp tình duyên, hôn nhân', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: _checkCouple,
                contentPadding: EdgeInsets.zero,
                activeColor: AppTheme.primaryRed,
                onChanged: (v) => setState(() => _checkCouple = v ?? false),
              ),
              if (_checkCouple) ...[
                TextField(
                  controller: _partnerNameCtrl,
                  decoration: InputDecoration(
                    labelText: 'Họ tên người yêu / vợ / chồng',
                    suffixIcon: VoiceInputButton(controller: _partnerNameCtrl),
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.favorite_border, color: AppTheme.primaryRed, size: 18),
                  label: Text(
                    'Ngày sinh đối phương: ${_partnerBirthDate.day}/${_partnerBirthDate.month}/${_partnerBirthDate.year}',
                    style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600),
                  ),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _partnerBirthDate,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => _partnerBirthDate = picked);
                  },
                ),
              ],
              CheckboxListTile(
                title: const Text('Xem số điện thoại hợp', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                value: _checkPhone,
                contentPadding: EdgeInsets.zero,
                activeColor: AppTheme.primaryRed,
                onChanged: (v) => setState(() => _checkPhone = v ?? false),
              ),
              if (_checkPhone)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: _phoneCtrl,
                    maxLines: 3,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nhập tối đa 3 số điện thoại (mỗi dòng 1 số)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.goldAccent),
                  icon: _loadingNum
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.search),
                  label: const Text('TRA CỨU NGAY', style: TextStyle(fontWeight: FontWeight.w800)),
                  onPressed: _loadingNum ? null : _lookupThanSoHoc,
                ),
              ),
            ],
          ),
        ),
        if (_numReport != null) ...[
          const SizedBox(height: 14),
          // Main Số Chủ Đạo Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppTheme.primaryRed, AppTheme.darkRed]),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(_numReport!.fullName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                if (_numReport!.birthDateText.isNotEmpty)
                  Text(_numReport!.birthDateText, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                const SizedBox(height: 8),
                const Text('SỐ CHỦ ĐẠO', style: TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1)),
                Text(
                  _numReport!.mainNumber,
                  style: const TextStyle(color: Colors.white, fontSize: 44, fontWeight: FontWeight.w900),
                ),
                Text(
                  _numReport!.isFromWeb ? 'Dữ liệu trực tiếp từ lichngaytot.com' : 'Chế độ ngoại tuyến',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 10),
                VoiceReadButton(
                  speakId: 'numerology_report',
                  compact: true,
                  label: 'Nghe AI đọc luận giải',
                  textBuilder: () {
                    final r = _numReport!;
                    final idxStr = r.indices.map((e) => '${e.label} ${e.value}').join(', ');
                    final bodyStr = r.blocks.take(12).map((b) => b.content).join('. ');
                    return '${r.fullName}. ${r.birthDateText}. Số chủ đạo là ${r.mainNumber}. $idxStr. $bodyStr';
                  },
                ),
              ],
            ),
          ),
          if (_numReport!.indices.isNotEmpty) ...[
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.35,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _numReport!.indices.length,
              itemBuilder: (ctx, i) {
                final idx = _numReport!.indices[i];
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderGray),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(idx.value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
                      Text(idx.label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                    ],
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderGray),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _numReport!.blocks.map((b) {
                if (b.type == ArticleBlockType.heading) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Text(
                      b.content,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(b.content, style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppTheme.textDark)),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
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
