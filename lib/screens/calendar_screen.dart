import 'package:flutter/material.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../widgets/voice_read_button.dart';
import 'category_feed_screen.dart';
import 'lichngaytot_web_tool_screen.dart';

class _XemNgayItem {
  final String title;
  final String subtitle;
  final String path;
  final IconData icon;
  final bool isArticleFeed;

  const _XemNgayItem({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.icon,
    this.isArticleFeed = false,
  });
}

class CalendarScreen extends StatefulWidget {
  final DateTime initialDate;
  final int initialSubTab;

  const CalendarScreen({
    super.key,
    required this.initialDate,
    this.initialSubTab = 0,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late DateTime _selectedDate;
  late DateTime _displayMonth;
  late DailyAlmanacData _almanac;
  bool _syncing = false;

  // Converter state
  DateTime _convSolar = DateTime.now();
  int _convLunarDay = 1;
  int _convLunarMonth = 1;
  int _convLunarYear = DateTime.now().year;
  bool _convIsLeap = false;
  String _convResult = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: widget.initialSubTab);
    _selectedDate = widget.initialDate;
    _displayMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
    _almanac = LunarCalendarEngine.buildDailyAlmanac(_selectedDate);
    _syncAlmanac(_selectedDate);

    final l = LunarCalendarEngine.solarToLunar(_convSolar.day, _convSolar.month, _convSolar.year);
    _convLunarDay = l.day;
    _convLunarMonth = l.month;
    _convLunarYear = l.year;
    _convIsLeap = l.isLeapMonth;
  }

  @override
  void didUpdateWidget(covariant CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != oldWidget.initialDate) {
      _selectDate(widget.initialDate);
    }
    if (widget.initialSubTab != oldWidget.initialSubTab) {
      _tabController.animateTo(widget.initialSubTab);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _syncAlmanac(DateTime d) async {
    setState(() => _syncing = true);
    final data = await LichNgayTotService.fetchDailyAlmanac(d);
    if (mounted) {
      setState(() {
        _almanac = data;
        _syncing = false;
      });
    }
  }

  void _selectDate(DateTime d) {
    setState(() {
      _selectedDate = d;
      _displayMonth = DateTime(d.year, d.month, 1);
      _almanac = LunarCalendarEngine.buildDailyAlmanac(d);
    });
    _syncAlmanac(d);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch Vạn Niên'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'Lịch Tháng'),
            Tab(text: 'Xem Ngày Chi Tiết'),
            Tab(text: '10 Mục Xem Ngày (Gốc)'),
            Tab(text: 'Đổi Ngày & Tết'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMonthTab(),
          _buildDetailTab(),
          _buildXemNgayHubTab(),
          _buildConverterTab(),
        ],
      ),
    );
  }

  Widget _buildMonthTab() {
    final daysInMonth = DateTime(_displayMonth.year, _displayMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_displayMonth.year, _displayMonth.month, 1).weekday; // 1=Mon..7=Sun
    final leadingEmpty = firstWeekday - 1;
    final totalCells = leadingEmpty + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Month navigation bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.blushPink,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.blushBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left, color: AppTheme.primaryRed),
                onPressed: () => setState(() {
                  _displayMonth = DateTime(_displayMonth.year, _displayMonth.month - 1, 1);
                }),
              ),
              Text(
                'Tháng ${_displayMonth.month} / ${_displayMonth.year}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.textDark),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: () => _selectDate(DateTime(today.year, today.month, today.day)),
                    child: const Text('Hôm nay', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: AppTheme.primaryRed),
                    onPressed: () => setState(() {
                      _displayMonth = DateTime(_displayMonth.year, _displayMonth.month + 1, 1);
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Weekday headers
        Row(
          children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].map((w) {
            final isSun = w == 'CN';
            return Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    w,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      color: isSun ? AppTheme.primaryRed : AppTheme.textMuted,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),

        // Calendar grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 0.88,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemCount: rows * 7,
          itemBuilder: (ctx, idx) {
            final dayNum = idx - leadingEmpty + 1;
            if (dayNum < 1 || dayNum > daysInMonth) {
              return const SizedBox.shrink();
            }
            final cellDate = DateTime(_displayMonth.year, _displayMonth.month, dayNum);
            final lunar = LunarCalendarEngine.solarToLunar(cellDate.day, cellDate.month, cellDate.year);
            final isSun = cellDate.weekday == DateTime.sunday;
            final isToday = cellDate.year == today.year &&
                cellDate.month == today.month &&
                cellDate.day == today.day;
            final isSelected = cellDate.year == _selectedDate.year &&
                cellDate.month == _selectedDate.month &&
                cellDate.day == _selectedDate.day;
            final isHd = LunarCalendarEngine.isHoangDaoDay(
              lunar.month,
              LunarCalendarEngine.dayChiIndex(lunar.julianDay),
            );

            return InkWell(
              onTap: () => _selectDate(cellDate),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryRed
                      : isToday
                          ? AppTheme.blushPink
                          : Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryRed
                        : isToday
                            ? AppTheme.primaryRed.withValues(alpha: 0.5)
                            : AppTheme.borderGray,
                  ),
                ),
                padding: const EdgeInsets.all(4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$dayNum',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : isSun
                                    ? AppTheme.primaryRed
                                    : AppTheme.textDark,
                          ),
                        ),
                        if (isHd)
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : AppTheme.goldAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Text(
                        lunar.day == 1 ? '${lunar.day}/${lunar.month}' : '${lunar.day}',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white70
                              : (lunar.day == 1 || lunar.day == 15)
                                  ? AppTheme.primaryRed
                                  : AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 14),
        // Selected Day Quick Summary Card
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_almanac.weekdayName}, ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: () => _tabController.animateTo(1),
                    child: const Text('Xem chi tiết', style: TextStyle(fontSize: 12.5)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Âm lịch: ${_almanac.lunarDate.day}/${_almanac.lunarDate.month}/${_almanac.lunarDate.year} (${_almanac.canChiYear})',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryRed),
              ),
              const SizedBox(height: 4),
              Text(
                'Ngày ${_almanac.canChiDay} • ${_almanac.isHoangDaoDay ? "Hoàng đạo (${_almanac.hoangDaoStarName})" : "Hắc đạo (${_almanac.hoangDaoStarName})"} • ${_almanac.truc.name}',
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailTab() {
    final d = _almanac;
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Date Picker Row
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 18, color: AppTheme.primaryRed),
                label: Text(
                  '${d.weekdayName}, ${d.solarDate.day}/${d.solarDate.month}/${d.solarDate.year}',
                  style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w700),
                ),
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(1920),
                    lastDate: DateTime(2050),
                  );
                  if (picked != null) _selectDate(picked);
                },
              ),
            ),
            if (_syncing)
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: VoiceReadButton(
                speakId: 'calendar_detail',
                label: 'Nghe AI đọc ngày này',
                textBuilder: () {
                  final hd = d.hoangDaoHours.map((h) => '${h.canChi} ${h.timeRange}').join(', ');
                  return '${d.weekdayName}, ngày ${d.solarDate.day} tháng ${d.solarDate.month} năm ${d.solarDate.year}. '
                      'Âm lịch ngày ${d.lunarDate.day} tháng ${d.lunarDate.month} năm ${d.canChiYear}, ngày ${d.canChiDay}. '
                      '${d.isHoangDaoDay ? "Ngày Hoàng Đạo" : "Ngày Hắc Đạo"}, ${d.truc.name}. '
                      'Nên làm: ${d.truc.nenLam}. Kiêng cữ: ${d.truc.kiengCu}. '
                      'Tuổi xung khắc: ${d.tuoiXungKhac}. '
                      'Giờ Hoàng Đạo: $hd. '
                      'Hướng xuất hành: Hỷ thần ${d.hyThan}, Tài thần ${d.taiThan}.';
                },
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.public, size: 18, color: AppTheme.primaryRed),
              label: const Text('Bản gốc', style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryRed),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                final dd = d.solarDate.day.toString().padLeft(2, '0');
                final mm = d.solarDate.month.toString().padLeft(2, '0');
                final yyyy = d.solarDate.year;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LichNgayTotWebToolScreen(
                      title: 'Xem ngày $dd/$mm/$yyyy',
                      path: '/xem-ngay-tot-xau-$dd-$mm-$yyyy',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 12),

        _almanacCard(
          '1. Lịch Âm Dương & Tiết Khí',
          [
            _kv('Dương lịch', '${d.solarDate.day}/${d.solarDate.month}/${d.solarDate.year} (${d.weekdayName})'),
            _kv('Âm lịch', '${d.lunarDate.day}/${d.lunarDate.month}/${d.lunarDate.year}${d.lunarDate.isLeapMonth ? " (Nhuận)" : ""}'),
            _kv('Can Chi', 'Ngày ${d.canChiDay}, Tháng ${d.canChiMonth}, Năm ${d.canChiYear}'),
            _kv('Đánh giá ngày', '${d.isHoangDaoDay ? "Ngày Hoàng Đạo" : "Ngày Hắc Đạo"} (Sao ${d.hoangDaoStarName})'),
            _kv('Tiết khí', d.tietKhi),
            _kv('Mặt trời (Hà Nội)', d.sunHaNoi),
            _kv('Mặt trời (TP.HCM)', d.sunHcm),
          ],
        ),
        const SizedBox(height: 12),

        _almanacCard(
          '2. Giờ Hoàng Đạo & Giờ Hắc Đạo',
          [
            const Text('Giờ Hoàng Đạo (Giờ Tốt):', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.goodGreen)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: d.hoangDaoHours
                  .map((h) => Chip(
                        label: Text('${h.canChi} (${h.timeRange}) • ${h.starName}', style: const TextStyle(fontSize: 11.5)),
                        backgroundColor: AppTheme.goodBg,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
            const SizedBox(height: 10),
            const Text('Giờ Hắc Đạo (Giờ Xấu):', style: TextStyle(fontWeight: FontWeight.w700, color: AppTheme.badOrange)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: d.hacDaoHours
                  .map((h) => Chip(
                        label: Text('${h.canChi} (${h.timeRange}) • ${h.starName}', style: const TextStyle(fontSize: 11.5)),
                        backgroundColor: AppTheme.badBg,
                        side: BorderSide.none,
                        visualDensity: VisualDensity.compact,
                      ))
                  .toList(),
            ),
          ],
        ),
        const SizedBox(height: 12),

        _almanacCard(
          '3. Ngũ Hành & Tuổi Xung Khắc',
          [
            _kv('Nạp âm ngày', d.napAm),
            _kv('Ngũ hành Can Chi', d.nguHanhDetail),
            _kv('Tuổi xung khắc', d.tuoiXungKhac),
            _kv('Hợp tuổi', d.lucHopTamHop),
          ],
        ),
        const SizedBox(height: 12),

        _almanacCard(
          '4. Trực Ngày & Hướng Xuất Hành',
          [
            _kv('Trực', '${d.truc.name} (${d.truc.rating})'),
            _kv('Nên làm', d.truc.nenLam),
            _kv('Kiêng cữ', d.truc.kiengCu),
            const Divider(height: 16),
            _kv('Hỷ Thần (Cầu may, hỷ sự)', d.hyThan),
            _kv('Tài Thần (Cầu tài lộc)', d.taiThan),
            _kv('Hắc Thần (Nên tránh)', d.hacThan),
          ],
        ),
        const SizedBox(height: 12),

        if (d.saoTot.isNotEmpty || d.saoXau.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _almanacCard(
              '5. Sao Tốt & Sao Xấu (Ngọc Hạp Thông Thư)',
              [
                if (d.saoTot.isNotEmpty) _kv('Sao tốt', d.saoTot.join(', ')),
                if (d.saoXau.isNotEmpty) _kv('Sao xấu', d.saoXau.join(', ')),
                if (d.nhanThan.isNotEmpty) _kv('Nhân thần', d.nhanThan),
                if (d.thaiThan.isNotEmpty) _kv('Thai thần', d.thaiThan),
              ],
            ),
          ),

        _almanacCard(
          '6. Nhị Thập Bát Tú (${d.saoNhiThapBatTu.name})',
          [
            _kv('Ngũ hành / Vật', '${d.saoNhiThapBatTu.nguHanh} • ${d.saoNhiThapBatTu.animal}'),
            _kv('Đánh giá', d.saoNhiThapBatTu.isGood ? 'Sao Tốt' : 'Sao Xấu'),
            _kv('Nên làm', d.saoNhiThapBatTu.nenLam),
            _kv('Kiêng cữ', d.saoNhiThapBatTu.kiengCu),
            Text(d.saoNhiThapBatTu.poem, style: const TextStyle(fontSize: 12.5, fontStyle: FontStyle.italic, color: AppTheme.textMuted)),
          ],
        ),
        const SizedBox(height: 12),

        _almanacCard(
          '7. Xuất Hành Lý Thuần Phong & Khổng Minh',
          [
            _kv('Khổng Minh', d.khongMinhDay),
            const Divider(height: 16),
            ...d.lyThuanPhongSlots.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.timeRange} — ${s.name} (${s.isGood ? "Tốt" : "Xấu"})',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: s.isGood ? AppTheme.goodGreen : AppTheme.badOrange,
                      ),
                    ),
                    Text(s.description, style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static const List<_XemNgayItem> _xemNgayItems = [
    _XemNgayItem(
      title: 'Lịch Ngày',
      subtitle: 'Xem ngày tốt xấu chi tiết',
      path: '/xem-ngay-tot-xau.html',
      icon: Icons.today,
    ),
    _XemNgayItem(
      title: 'Lịch Tuần',
      subtitle: 'Xem lịch âm dương theo tuần',
      path: '/lich-tuan.html',
      icon: Icons.view_week_outlined,
    ),
    _XemNgayItem(
      title: 'Lịch Tháng',
      subtitle: 'Bảng lịch âm dương từng tháng',
      path: '/lich-thang.html',
      icon: Icons.calendar_view_month,
    ),
    _XemNgayItem(
      title: 'Lịch Năm 2026',
      subtitle: 'Toàn cảnh Lịch Vạn Niên 2026',
      path: '/lich-am-duong-nam-2026.html',
      icon: Icons.calendar_today,
    ),
    _XemNgayItem(
      title: 'Lịch Âm',
      subtitle: 'Tra cứu Lịch Âm Dương hôm nay',
      path: '/lich-am-duong.html',
      icon: Icons.brightness_3_outlined,
    ),
    _XemNgayItem(
      title: 'Đổi lịch âm dương',
      subtitle: 'Công cụ chuyển đổi ngày Âm ↔ Dương',
      path: '/doi-ngay-am-duong.html',
      icon: Icons.swap_horiz,
    ),
    _XemNgayItem(
      title: 'Chọn ngày tốt',
      subtitle: 'Bài viết chọn ngày lành tháng tốt',
      path: '/chon-ngay-tot-c280-p0.html',
      icon: Icons.event_available,
      isArticleFeed: true,
    ),
    _XemNgayItem(
      title: 'Xem ngày tốt cho việc',
      subtitle: 'Khai trương, cưới hỏi, động thổ, nhập trạch...',
      path: '/xem-ngay-tot-cho-viec.html',
      icon: Icons.work_outline,
    ),
    _XemNgayItem(
      title: 'Bao nhiêu ngày kể từ',
      subtitle: 'Đếm số ngày giữa 2 mốc thời gian',
      path: '/da-bao-nhieu-ngay-ke-tu-ngay.html',
      icon: Icons.hourglass_bottom,
    ),
    _XemNgayItem(
      title: 'Còn bao nhiêu ngày nữa đến Tết 2026',
      subtitle: 'Đếm ngược Tết Nguyên Đán',
      path: '/con-bao-nhieu-ngay-nua-den-tet.html',
      icon: Icons.celebration_outlined,
    ),
  ];

  Widget _buildXemNgayHubTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.primaryRed, AppTheme.darkRed]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                backgroundColor: Color(0xFFFFD875),
                foregroundColor: AppTheme.darkRed,
                child: Icon(Icons.verified, size: 20),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '10 Mục Xem Ngày Chính Thống',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tích hợp nguyên bản nội dung từ lichngaytot.com/xem-ngay-tot-xau.html — sạch quảng cáo.',
                      style: TextStyle(fontSize: 11.5, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.55,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
          ),
          itemCount: _xemNgayItems.length,
          itemBuilder: (ctx, i) {
            final item = _xemNgayItems[i];
            return InkWell(
              onTap: () {
                if (item.isArticleFeed) {
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => CategoryFeedScreen(title: item.title, path: item.path),
                    ),
                  );
                } else {
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => LichNgayTotWebToolScreen(title: item.title, path: item.path),
                    ),
                  );
                }
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderGray),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppTheme.blushPink,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(item.icon, color: AppTheme.primaryRed, size: 18),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.isArticleFeed ? AppTheme.iceBlue : AppTheme.goodBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.isArticleFeed ? 'Bài viết' : 'Nguyên bản',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: item.isArticleFeed ? const Color(0xFF1D4ED8) : AppTheme.goodGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: AppTheme.textDark, height: 1.2),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10.5, color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildConverterTab() {
    // Next Tet Nguyen Dan countdown
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final currentLunar = LunarCalendarEngine.solarToLunar(today.day, today.month, today.year);
    final nextTetLunarYear = currentLunar.month == 1 && currentLunar.day == 1
        ? currentLunar.year
        : currentLunar.year + 1;
    final nextTetSolar = LunarCalendarEngine.lunarToSolar(1, 1, nextTetLunarYear, false);
    final daysToTet = nextTetSolar.difference(today).inDays;

    final solarToLunarRes = LunarCalendarEngine.solarToLunar(_convSolar.day, _convSolar.month, _convSolar.year);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // Tet Countdown Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.primaryRed, AppTheme.darkRed]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Text(
                'ĐẾM NGƯỢC TẾT NGUYÊN ĐÁN',
                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8),
              ),
              const SizedBox(height: 6),
              Text(
                '$daysToTet ngày',
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
              ),
              Text(
                'Mùng 1 Tết ${LunarCalendarEngine.canChiYear(nextTetLunarYear)} (${nextTetSolar.day}/${nextTetSolar.month}/${nextTetSolar.year})',
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Solar -> Lunar
        _almanacCard(
          'Đổi Dương Lịch → Âm Lịch',
          [
            OutlinedButton.icon(
              icon: const Icon(Icons.date_range, color: AppTheme.primaryRed),
              label: Text(
                'Chọn ngày Dương: ${_convSolar.day}/${_convSolar.month}/${_convSolar.year}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.textDark),
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _convSolar,
                  firstDate: DateTime(1900),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _convSolar = picked);
              },
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppTheme.blushPink, borderRadius: BorderRadius.circular(10)),
              child: Text(
                'Âm lịch: ${solarToLunarRes.day}/${solarToLunarRes.month}/${solarToLunarRes.year}'
                '${solarToLunarRes.isLeapMonth ? " (Nhuận)" : ""}\n'
                'Can Chi: Ngày ${LunarCalendarEngine.canChiDay(solarToLunarRes.julianDay)}, '
                'Tháng ${LunarCalendarEngine.canChiMonth(solarToLunarRes.month, solarToLunarRes.year)}, '
                'Năm ${LunarCalendarEngine.canChiYear(solarToLunarRes.year)}',
                style: const TextStyle(fontWeight: FontWeight.w700, height: 1.45),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Lunar -> Solar
        _almanacCard(
          'Đổi Âm Lịch → Dương Lịch',
          [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _convLunarDay,
                    decoration: const InputDecoration(labelText: 'Ngày Âm', border: OutlineInputBorder()),
                    items: List.generate(30, (i) => i + 1)
                        .map((d) => DropdownMenuItem(value: d, child: Text('$d')))
                        .toList(),
                    onChanged: (v) => setState(() => _convLunarDay = v ?? 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _convLunarMonth,
                    decoration: const InputDecoration(labelText: 'Tháng Âm', border: OutlineInputBorder()),
                    items: List.generate(12, (i) => i + 1)
                        .map((m) => DropdownMenuItem(value: m, child: Text('Tháng $m')))
                        .toList(),
                    onChanged: (v) => setState(() => _convLunarMonth = v ?? 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _convLunarYear,
                    decoration: const InputDecoration(labelText: 'Năm Âm', border: OutlineInputBorder()),
                    items: List.generate(101, (i) => 1950 + i)
                        .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                        .toList(),
                    onChanged: (v) => setState(() => _convLunarYear = v ?? 2026),
                  ),
                ),
              ],
            ),
            CheckboxListTile(
              title: const Text('Tháng nhuận', style: TextStyle(fontSize: 13.5)),
              value: _convIsLeap,
              contentPadding: EdgeInsets.zero,
              onChanged: (v) => setState(() => _convIsLeap = v ?? false),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                onPressed: () {
                  final s = LunarCalendarEngine.lunarToSolar(
                    _convLunarDay,
                    _convLunarMonth,
                    _convLunarYear,
                    _convIsLeap,
                  );
                  setState(() {
                    _convResult =
                        'Dương lịch: ${LunarCalendarEngine.weekdayNames[s.weekday - 1]}, ${s.day}/${s.month}/${s.year}';
                  });
                },
                child: const Text('Chuyển đổi'),
              ),
            ),
            if (_convResult.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.goodBg, borderRadius: BorderRadius.circular(10)),
                child: Text(_convResult, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.goodGreen)),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _almanacCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryRed),
          ),
          const Divider(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text('$k:', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(fontSize: 13, color: AppTheme.textDark, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
