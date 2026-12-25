import 'package:flutter/material.dart';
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
  final Map<int, GlobalKey> _numSegKeys = {};
  int? _lastNumSeg;

  // 5. Kiến thức
  List<ArticleItem> _articles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    VoiceService.instance.addListener(_onNumVoiceTick);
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
    VoiceService.instance.removeListener(_onNumVoiceTick);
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

  void _onNumVoiceTick() {
    if (!mounted) return;
    final voice = VoiceService.instance;
    if (voice.activeSpeakId == 'numerology_report' && voice.currentSegmentIndex != null) {
      final segIdx = voice.currentSegmentIndex!;
      if (segIdx != _lastNumSeg) {
        _lastNumSeg = segIdx;
        final keyCtx = _numSegKeys[segIdx]?.currentContext;
        if (keyCtx != null) {
          Scrollable.ensureVisible(
            keyCtx,
            duration: const Duration(milliseconds: 350),
            alignment: 0.25,
          );
        }
      }
      setState(() {});
    } else if (_lastNumSeg != null) {
      _lastNumSeg = null;
      setState(() {});
    }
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
                  label: 'Nghe AI đọc toàn bộ',
                  segmentsBuilder: () {
                    final r = _numReport!;
                    final idxStr = r.indices.map((e) => '${e.label} ${e.value}').join(', ');
                    return [
                      '${r.fullName}. ${r.birthDateText}. Số chủ đạo là ${r.mainNumber}. $idxStr.',
                      ...r.blocks.where((b) => b.type != ArticleBlockType.image).map((b) => b.content),
                    ];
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
          ...() {
            final voice = VoiceService.instance;
            final activeSeg = voice.activeSpeakId == 'numerology_report' ? voice.currentSegmentIndex : null;
            int segCursor = 1; // 0 is the intro summary
            final List<Widget> cards = [];
            String currentHeading = 'Luận giải chi tiết';
            int? currentHeadingSeg;
            List<(int segIdx, ArticleBlock block)> currentItems = [];

            void flushSection() {
              if (currentItems.isEmpty && currentHeadingSeg == null) return;
              cards.add(
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.borderGray),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        key: currentHeadingSeg != null ? _numSegKeys.putIfAbsent(currentHeadingSeg, () => GlobalKey()) : null,
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: (currentHeadingSeg != null && activeSeg == currentHeadingSeg)
                              ? const Color(0xFFFFF3C4)
                              : AppTheme.blushPink,
                          border: const Border(left: BorderSide(color: AppTheme.primaryRed, width: 4)),
                        ),
                        child: Text(
                          currentHeading,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: currentItems.map((entry) {
                            final isCurrent = activeSeg == entry.$1;
                            final key = _numSegKeys.putIfAbsent(entry.$1, () => GlobalKey());
                            return AnimatedContainer(
                              key: key,
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: isCurrent ? const EdgeInsets.all(8) : EdgeInsets.zero,
                              decoration: isCurrent
                                  ? BoxDecoration(
                                      color: const Color(0xFFFFF3C4),
                                      borderRadius: BorderRadius.circular(8),
                                      border: const Border(left: BorderSide(color: AppTheme.primaryRed, width: 3.5)),
                                    )
                                  : null,
                              child: Text(
                                entry.$2.content,
                                style: const TextStyle(fontSize: 13.5, height: 1.5, color: AppTheme.textDark),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              );
              currentItems = [];
            }

            for (final b in _numReport!.blocks) {
              if (b.type == ArticleBlockType.image) continue;
              final sIdx = segCursor++;
              if (b.type == ArticleBlockType.heading) {
                flushSection();
                currentHeading = b.content;
                currentHeadingSeg = sIdx;
              } else {
                currentItems.add((sIdx, b));
              }
            }
            flushSection();
            return cards;
          }(),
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
