import 'package:flutter/material.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/article_card.dart';
import '../widgets/voice_input_button.dart';
import '../widgets/voice_read_button.dart';
import 'article_detail_screen.dart';

class TuViScreen extends StatefulWidget {
  final UserProfileService profileService;

  const TuViScreen({super.key, required this.profileService});

  @override
  State<TuViScreen> createState() => _TuViScreenState();
}

class _TuViScreenState extends State<TuViScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ArticleItem> _articles = [];
  bool _loading = true;
  int _selectedZodiac = 0;

  // Lá số tử vi form state
  final _nameCtrl = TextEditingController();
  DateTime _birthDate = DateTime(1996, 12, 24);
  int _birthHour = 10;
  bool _isMale = true;
  int _targetYear = DateTime.now().year;
  Map<String, String>? _laSoResult;

  // Sao hạn state
  int _saoBirthYear = 1996;
  int _saoTargetYear = DateTime.now().year;
  bool _saoMale = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final p = widget.profileService.profile;
    if (p.isConfigured) {
      _nameCtrl.text = p.name;
      _birthDate = p.birthDate!;
      _isMale = p.isMale;
      _saoBirthYear = p.birthDate!.year;
      _saoMale = p.isMale;
    }
    _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadArticles({bool refresh = false}) async {
    setState(() => _loading = true);
    final items = await LichNgayTotService.fetchCategoryArticles(
      '/tu-vi.html',
      categoryName: 'Tử Vi',
      forceRefresh: refresh,
    );
    if (mounted) {
      setState(() {
        _articles = items;
        _loading = false;
      });
    }
  }

  void _generateLaSo() {
    final lunar = LunarCalendarEngine.solarToLunar(
      _birthDate.day,
      _birthDate.month,
      _birthDate.year,
    );
    final bCan = LunarCalendarEngine.yearCanIndex(lunar.year);
    final bChi = LunarCalendarEngine.yearChiIndex(lunar.year);
    final menh = LunarCalendarEngine.napAm(bCan, bChi);
    final sao = LunarCalendarEngine.saoHanCuuDieu(lunar.year, _targetYear, _isMale);
    final batTrach = LunarCalendarEngine.batTrach(lunar.year, _isMale);

    // Cung Mệnh = (Tháng sinh + Giờ sinh)
    final hChi = LunarCalendarEngine.hourChiIndex(_birthHour);
    final cungMenhIdx = (2 + (lunar.month - 1) - hChi + 12) % 12;
    final cungThanIdx = (2 + (lunar.month - 1) + hChi) % 12;

    // Âm Dương thuận nghịch
    final isDuongNam = (bCan % 2 == 0) == _isMale;

    setState(() {
      _laSoResult = {
        'hoTen': _nameCtrl.text.trim().isEmpty ? 'Đương số' : _nameCtrl.text.trim(),
        'duongLich': '${_birthDate.day}/${_birthDate.month}/${_birthDate.year} (${_birthHour}h)',
        'amLich': '${lunar.day}/${lunar.month}/${lunar.year} (${LunarCalendarEngine.canChiYear(lunar.year)})',
        'tuTru': 'Năm ${LunarCalendarEngine.canChiYear(lunar.year)} • '
            'Tháng ${LunarCalendarEngine.canChiMonth(lunar.month, lunar.year)} • '
            'Ngày ${LunarCalendarEngine.canChiDay(lunar.julianDay)} • '
            'Giờ ${LunarCalendarEngine.canChiHour(_birthHour, lunar.julianDay)}',
        'banMenh': '$menh (${isDuongNam ? "Âm Dương thuận lý" : "Âm Dương nghịch lý"})',
        'cungMenhThan': 'Mệnh tại ${LunarCalendarEngine.chiList[cungMenhIdx]} • Thân tại ${LunarCalendarEngine.chiList[cungThanIdx]}',
        'quaiMenh': '${batTrach['quai']} — ${batTrach['nhom']}',
        'vanHan': 'Năm $_targetYear (${sao['tuoiMu']}): ${sao['sao']}\nHạn: ${sao['han']}',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tử Vi & Lá Số'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: '12 Con Giáp'),
            Tab(text: 'Lấy Lá Số'),
            Tab(text: 'Sao Hạn'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildZodiacFeedTab(),
          _buildLaSoTab(),
          _buildSaoHanTab(),
        ],
      ),
    );
  }

  Widget _buildZodiacFeedTab() {
    return Column(
      children: [
        // 12 Con Giáp horizontal strip
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: 12,
              itemBuilder: (ctx, i) {
                final selected = _selectedZodiac == i;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: InkWell(
                    onTap: () => setState(() => _selectedZodiac = i),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 58,
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primaryRed : AppTheme.blushPink,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? AppTheme.primaryRed : AppTheme.blushBorder,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(LunarCalendarEngine.chiEmojis[i], style: const TextStyle(fontSize: 22)),
                          const SizedBox(height: 2),
                          Text(
                            LunarCalendarEngine.chiList[i],
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : AppTheme.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const Divider(),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryRed))
              : RefreshIndicator(
                  color: AppTheme.primaryRed,
                  onRefresh: () => _loadArticles(refresh: true),
                  child: ListView(
                    padding: const EdgeInsets.all(14),
                    children: [
                      // Selected Zodiac Summary
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.creamSurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(LunarCalendarEngine.chiEmojis[_selectedZodiac], style: const TextStyle(fontSize: 32)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tuổi ${LunarCalendarEngine.chiList[_selectedZodiac]} (${LunarCalendarEngine.chiAnimals[_selectedZodiac]})',
                                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                  ),
                                  Text(
                                    'Ngũ hành: ${LunarCalendarEngine.nguHanhOfChi(_selectedZodiac)} • ${LunarCalendarEngine.lucHopTamHop(_selectedZodiac)}',
                                    style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      ..._articles.map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ArticleCard(
                            article: a,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ArticleDetailScreen(article: a)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildLaSoTab() {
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
                'Thông Tin Lập Lá Số Tử Vi',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Họ và Tên',
                  suffixIcon: VoiceInputButton(controller: _nameCtrl),
                  border: const OutlineInputBorder(),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.cake, size: 18, color: AppTheme.primaryRed),
                      label: Text(
                        '${_birthDate.day}/${_birthDate.month}/${_birthDate.year}',
                        style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _birthDate,
                          firstDate: DateTime(1920),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setState(() => _birthDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _birthHour,
                      decoration: const InputDecoration(labelText: 'Giờ sinh', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                      items: List.generate(24, (h) => h)
                          .map((h) => DropdownMenuItem(value: h, child: Text('${h}h (${LunarCalendarEngine.chiList[LunarCalendarEngine.hourChiIndex(h)]})')))
                          .toList(),
                      onChanged: (v) => setState(() => _birthHour = v ?? 10),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Nam'),
                    selected: _isMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _isMale = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Nữ'),
                    selected: !_isMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _isMale = false),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<int>(
                      initialValue: _targetYear,
                      decoration: const InputDecoration(labelText: 'Năm xem', border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                      items: List.generate(15, (i) => 2022 + i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _targetYear = v ?? DateTime.now().year),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                  onPressed: _generateLaSo,
                  child: const Text('Lấy Lá Số Tử Vi', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
        if (_laSoResult != null) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.creamSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.blushBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THIÊN BÀN LÁ SỐ: ${_laSoResult!['hoTen']!.toUpperCase()}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
                ),
                const Divider(height: 16),
                _row('Dương lịch', _laSoResult!['duongLich']!),
                _row('Âm lịch', _laSoResult!['amLich']!),
                _row('Tứ trụ', _laSoResult!['tuTru']!),
                _row('Bản mệnh', _laSoResult!['banMenh']!),
                _row('An Mệnh - Thân', _laSoResult!['cungMenhThan']!),
                _row('Quái mệnh', _laSoResult!['quaiMenh']!),
                _row('Vận hạn', _laSoResult!['vanHan']!),
                const SizedBox(height: 10),
                VoiceReadButton(
                  speakId: 'laso_tuvi',
                  label: 'Nghe AI đọc lá số',
                  textBuilder: () => 'Thiên bàn lá số ${_laSoResult!['hoTen']}. '
                      'Âm lịch ${_laSoResult!['amLich']}. '
                      'Tứ trụ: ${_laSoResult!['tuTru']}. '
                      'Bản mệnh ${_laSoResult!['banMenh']}. '
                      '${_laSoResult!['cungMenhThan']}. '
                      'Quái mệnh ${_laSoResult!['quaiMenh']}. '
                      '${_laSoResult!['vanHan']}.',
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSaoHanTab() {
    final sao = LunarCalendarEngine.saoHanCuuDieu(_saoBirthYear, _saoTargetYear, _saoMale);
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
                'Tra Cứu Sao Hạn & Tuổi Làm Nhà',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _saoBirthYear,
                      decoration: const InputDecoration(labelText: 'Năm sinh', border: OutlineInputBorder()),
                      items: List.generate(90, (i) => 1940 + i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _saoBirthYear = v ?? 1996),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: _saoTargetYear,
                      decoration: const InputDecoration(labelText: 'Năm xem hạn', border: OutlineInputBorder()),
                      items: List.generate(15, (i) => 2022 + i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                          .toList(),
                      onChanged: (v) => setState(() => _saoTargetYear = v ?? 2026),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Nam mạng'),
                    selected: _saoMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _saoMale = true),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Nữ mạng'),
                    selected: !_saoMale,
                    selectedColor: AppTheme.blushPink,
                    onSelected: (_) => setState(() => _saoMale = false),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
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
              _row('Tuổi âm (tuổi mụ)', sao['tuoiMu']!),
              _row('Ngũ hành nạp âm', sao['menh']!),
              _row('Sao chiếu mệnh', sao['sao']!),
              _row('Hạn năm', sao['han']!),
              const Divider(height: 16),
              const Text('Xem Tuổi Xây Nhà:', style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.primaryRed)),
              const SizedBox(height: 6),
              _row('Tam Tai', sao['tamTai']!),
              _row('Kim Lâu', sao['kimLau']!),
              _row('Hoang Ốc', sao['hoangOc']!),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text('$k:', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontSize: 13, color: AppTheme.textDark, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
