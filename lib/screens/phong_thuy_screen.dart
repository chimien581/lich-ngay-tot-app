import 'package:flutter/material.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';

class PhongThuyScreen extends StatefulWidget {
  final UserProfileService profileService;

  const PhongThuyScreen({super.key, required this.profileService});

  @override
  State<PhongThuyScreen> createState() => _PhongThuyScreenState();
}

class _PhongThuyScreenState extends State<PhongThuyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Thước Lỗ Ban state
  int _rulerType = 0; // 0: 52.2cm, 1: 42.9cm, 2: 38.8cm
  double _mmValue = 810; // 81.0 cm

  // Hướng nhà state
  int _houseBirthYear = 1996;
  bool _houseMale = true;

  // Thần số học state
  final _numNameCtrl = TextEditingController();
  DateTime _numBirthDate = DateTime(1996, 12, 24);

  // Articles
  List<ArticleItem> _articles = [];
  bool _loading = true;

  static const List<String> _cung52 = [
    'Quý Nhân (Tốt)', 'Hiểm Họa (Xấu)', 'Thiên Tai (Xấu)', 'Thiên Tài (Tốt)',
    'Nhân Lộc (Tốt)', 'Cô Độc (Xấu)', 'Thiên Tặc (Xấu)', 'Tể Tướng (Tốt)',
  ];
  static const List<bool> _good52 = [true, false, false, true, true, false, false, true];

  static const List<String> _cung42 = [
    'Tài (Tốt)', 'Bệnh (Xấu)', 'Ly (Xấu)', 'Nghĩa (Tốt)',
    'Quan (Tốt)', 'Kiếp (Xấu)', 'Hại (Xấu)', 'Bản (Tốt)',
  ];
  static const List<bool> _good42 = [true, false, false, true, true, false, false, true];

  static const List<String> _cung38 = [
    'Đinh (Tốt)', 'Hại (Xấu)', 'Vượng (Tốt)', 'Khổ (Xấu)',
    'Nghĩa (Tốt)', 'Quan (Tốt)', 'Tử (Xấu)', 'Hưng (Tốt)', 'Thất (Xấu)', 'Tài (Tốt)',
  ];
  static const List<bool> _good38 = [true, false, true, false, true, true, false, true, false, true];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    final p = widget.profileService.profile;
    if (p.isConfigured) {
      _houseBirthYear = p.birthDate!.year;
      _houseMale = p.isMale;
      _numNameCtrl.text = p.name;
      _numBirthDate = p.birthDate!;
    }
    _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _numNameCtrl.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phong Thủy & Thần Số'),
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
            Tab(text: 'Hướng Nhà'),
            Tab(text: 'Thần Số Học'),
            Tab(text: 'Kiến Thức'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoBanTab(),
          _buildHuongNhaTab(),
          _buildThanSoTab(),
          _buildArticlesTab(),
        ],
      ),
    );
  }

  Widget _buildLoBanTab() {
    final double cycleMm = _rulerType == 0 ? 522.0 : (_rulerType == 1 ? 429.0 : 388.0);
    final List<String> cungNames = _rulerType == 0 ? _cung52 : (_rulerType == 1 ? _cung42 : _cung38);
    final List<bool> goodFlags = _rulerType == 0 ? _good52 : (_rulerType == 1 ? _good42 : _good38);

    final double mod = _mmValue % cycleMm;
    final int idx = ((mod / cycleMm) * cungNames.length).floor().clamp(0, cungNames.length - 1);
    final bool isGood = goodFlags[idx];

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('52.2cm\nThông thủy', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5))),
            ButtonSegment(value: 1, label: Text('42.9cm\nDương trạch', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5))),
            ButtonSegment(value: 2, label: Text('38.8cm\nÂm phần', textAlign: TextAlign.center, style: TextStyle(fontSize: 11.5))),
          ],
          selected: {_rulerType},
          onSelectionChanged: (s) => setState(() => _rulerType = s.first),
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isGood ? AppTheme.goodBg : AppTheme.badBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isGood ? AppTheme.goodGreen : AppTheme.badOrange),
          ),
          child: Column(
            children: [
              Text(
                '${(_mmValue / 10).toStringAsFixed(1)} cm  (${_mmValue.round()} mm)',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppTheme.textDark),
              ),
              const SizedBox(height: 6),
              Text(
                cungNames[idx],
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: isGood ? AppTheme.goodGreen : AppTheme.badOrange,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isGood ? 'Kích thước CÁT (Nên dùng)' : 'Kích thước HUNG (Nên tránh)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isGood ? AppTheme.goodGreen : AppTheme.badOrange,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        const Text('Kéo thanh thước (mm):', style: TextStyle(fontWeight: FontWeight.w700)),
        Slider(
          value: _mmValue,
          min: 100,
          max: 3000,
          divisions: 290,
          activeColor: AppTheme.primaryRed,
          label: '${(_mmValue / 10).toStringAsFixed(1)} cm',
          onChanged: (v) => setState(() => _mmValue = v),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton(
              onPressed: () => setState(() => _mmValue = (_mmValue - 10).clamp(100, 3000)),
              child: const Text('- 1 cm'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => _mmValue = (_mmValue + 10).clamp(100, 3000)),
              child: const Text('+ 1 cm'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.borderGray),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Các cung trên thước:', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: List.generate(cungNames.length, (i) {
                  final g = goodFlags[i];
                  return Chip(
                    label: Text(cungNames[i], style: TextStyle(fontSize: 11.5, color: g ? AppTheme.goodGreen : AppTheme.badOrange, fontWeight: FontWeight.w700)),
                    backgroundColor: g ? AppTheme.goodBg : AppTheme.badBg,
                    side: BorderSide(color: i == idx ? AppTheme.textDark : Colors.transparent),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHuongNhaTab() {
    final bt = LunarCalendarEngine.batTrach(_houseBirthYear, _houseMale);
    final huongTot = bt['huongTot'] as List<String>;
    final huongXau = bt['huongXau'] as List<String>;
    const totLabels = ['Sinh Khí (Tài lộc)', 'Thiên Y (Sức khỏe)', 'Diên Niên (Gia đạo)', 'Phục Vị (Bình yên)'];
    const xauLabels = ['Tuyệt Mệnh', 'Ngũ Quỷ', 'Lục Sát', 'Họa Hại'];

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
              const Text('Xem Hướng Nhà Theo Tuổi (Bát Trạch)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _houseBirthYear,
                decoration: const InputDecoration(labelText: 'Năm sinh gia chủ', border: OutlineInputBorder()),
                items: List.generate(90, (i) => 1940 + i)
                    .map((y) => DropdownMenuItem(value: y, child: Text('$y (${LunarCalendarEngine.canChiYear(y)})')))
                    .toList(),
                onChanged: (v) => setState(() => _houseBirthYear = v ?? 1996),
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
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppTheme.creamSurface, borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quái mệnh: ${bt['quai']} — ${bt['nhom']}', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
              const Divider(height: 16),
              const Text('4 Hướng Tốt:', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.goodGreen)),
              const SizedBox(height: 6),
              ...List.generate(4, (i) => Text('• ${huongTot[i]} — ${totLabels[i]}', style: const TextStyle(fontSize: 13.5, height: 1.4))),
              const SizedBox(height: 10),
              const Text('4 Hướng Xấu (Nên tránh):', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.badOrange)),
              const SizedBox(height: 6),
              ...List.generate(4, (i) => Text('• ${huongXau[i]} — ${xauLabels[i]}', style: const TextStyle(fontSize: 13.5, height: 1.4))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildThanSoTab() {
    final res = LunarCalendarEngine.thanSoHoc(_numNameCtrl.text, _numBirthDate);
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
              const Text('Tra Cứu Thần Số Học Online', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
              const SizedBox(height: 12),
              TextField(
                controller: _numNameCtrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Họ và tên đầy đủ', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.cake, color: AppTheme.primaryRed),
                label: Text('Ngày sinh: ${_numBirthDate.day}/${_numBirthDate.month}/${_numBirthDate.year}', style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700)),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _numBirthDate,
                    firstDate: DateTime(1920),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _numBirthDate = picked);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            _numCard('Số Chủ Đạo', res['soChuDao']!, true),
            _numCard('Chỉ Số Sứ Mệnh', res['suMenh']!, false),
            _numCard('Chỉ Số Linh Hồn', res['linhHon']!, false),
            _numCard('Chỉ Số Nhân Cách', res['nhanCach']!, false),
          ],
        ),
      ],
    );
  }

  Widget _numCard(String title, int val, bool highlight) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight ? AppTheme.primaryRed : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: highlight ? AppTheme.primaryRed : AppTheme.borderGray),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$val',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: highlight ? Colors.white : AppTheme.primaryRed),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: highlight ? Colors.white : AppTheme.textDark),
          ),
        ],
      ),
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
