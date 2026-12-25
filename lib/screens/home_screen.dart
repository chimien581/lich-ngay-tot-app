import 'package:flutter/material.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/article_card.dart';
import '../widgets/birth_profile_dialog.dart';
import '../widgets/daily_calendar_card.dart';
import '../widgets/voice_read_button.dart';
import 'article_detail_screen.dart';
import 'category_feed_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserProfileService profileService;
  final AuthService authService;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<DateTime> onOpenCalendarDetail;

  const HomeScreen({
    super.key,
    required this.profileService,
    required this.authService,
    required this.onNavigateTab,
    required this.onOpenCalendarDetail,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();
  late DailyAlmanacData _almanac;
  List<ArticleItem> _articles = [];
  bool _loadingArticles = true;
  String _selectedChannelPath = '/';

  @override
  void initState() {
    super.initState();
    _almanac = LunarCalendarEngine.buildDailyAlmanac(_selectedDate);
    _syncDailyAlmanac(_selectedDate);
    _loadArticles('/');
  }

  Future<void> _syncDailyAlmanac(DateTime date) async {
    final synced = await LichNgayTotService.fetchDailyAlmanac(date);
    if (mounted &&
        synced.solarDate.year == _selectedDate.year &&
        synced.solarDate.month == _selectedDate.month &&
        synced.solarDate.day == _selectedDate.day) {
      setState(() => _almanac = synced);
    }
  }

  Future<void> _loadArticles(String path, {bool refresh = false}) async {
    setState(() {
      _selectedChannelPath = path;
      _loadingArticles = true;
    });
    final items = await LichNgayTotService.fetchCategoryArticles(
      path,
      categoryName: path == '/' ? 'Nổi bật' : _channelTitle(path),
      forceRefresh: refresh,
    );
    if (mounted) {
      setState(() {
        _articles = items;
        _loadingArticles = false;
      });
    }
  }

  String _channelTitle(String path) {
    for (final c in LichNgayTotService.allChannels) {
      if (c.path == path) return c.title;
    }
    return 'Nổi bật';
  }

  void _onDateChanged(DateTime next) {
    setState(() {
      _selectedDate = next;
      _almanac = LunarCalendarEngine.buildDailyAlmanac(next);
    });
    _syncDailyAlmanac(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '☯',
                style: TextStyle(fontSize: 16, color: AppTheme.primaryRed),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LịchNgàyTỐT',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Đón lành - Tránh dữ',
                  style: TextStyle(fontSize: 10.5, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: widget.profileService,
            builder: (ctx, _) {
              final configured = widget.profileService.profile.isConfigured;
              return IconButton(
                onPressed: () => showBirthProfileDialog(context, widget.profileService),
                icon: Icon(
                  configured ? Icons.cake : Icons.cake_outlined,
                  size: 20,
                  color: Colors.white,
                ),
                tooltip: 'Cài đặt ngày sinh',
              );
            },
          ),
          AnimatedBuilder(
            animation: widget.authService,
            builder: (ctx, _) {
              final loggedIn = widget.authService.isLoggedIn;
              return TextButton.icon(
                onPressed: () async {
                  if (!loggedIn) {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(authService: widget.authService),
                      ),
                    );
                  } else {
                    widget.onNavigateTab(4);
                  }
                },
                icon: Icon(
                  loggedIn ? Icons.account_circle : Icons.person_outline,
                  size: 16,
                  color: Colors.white,
                ),
                label: Text(
                  loggedIn ? widget.authService.email.split('@').first : 'Đăng nhập',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryRed,
        onRefresh: () async {
          await Future.wait([
            _syncDailyAlmanac(_selectedDate),
            _loadArticles(_selectedChannelPath, refresh: true),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
          children: [
            // Personalized banner if user configured birth date
            AnimatedBuilder(
              animation: widget.profileService,
              builder: (ctx, _) {
                final p = widget.profileService.profile;
                if (!p.isConfigured) return const SizedBox.shrink();
                final bLunar = LunarCalendarEngine.solarToLunar(
                  p.birthDate!.day,
                  p.birthDate!.month,
                  p.birthDate!.year,
                );
                final canChi = LunarCalendarEngine.canChiYear(bLunar.year);
                final menh = LunarCalendarEngine.napAm(
                  LunarCalendarEngine.yearCanIndex(bLunar.year),
                  LunarCalendarEngine.yearChiIndex(bLunar.year),
                );
                final sao = LunarCalendarEngine.saoHanCuuDieu(
                  bLunar.year,
                  _selectedDate.year,
                  p.isMale,
                );
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.iceBlue,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFC8DCF4)),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppTheme.primaryRed,
                        foregroundColor: Colors.white,
                        radius: 18,
                        child: Icon(Icons.auto_awesome, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.name.isNotEmpty ? p.name : "Bạn"} • Tuổi $canChi ($menh)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppTheme.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sao ${_selectedDate.year}: ${sao['sao']!.split('(').first.trim()}',
                              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onNavigateTab(2),
                        child: const Text('Xem', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Hero Daily Calendar Card
            DailyCalendarCard(
              data: _almanac,
              onDateChanged: _onDateChanged,
              onViewDetail: () => widget.onOpenCalendarDetail(_selectedDate),
            ),

            const SizedBox(height: 12),

            // AI Voice Summary Bar for Today
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.blushPink,
                    AppTheme.creamSurface,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.45)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppTheme.primaryRed,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.record_voice_over, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trợ lý AI Lịch Ngày Tốt',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppTheme.textDark),
                        ),
                        Text(
                          'Nghe tóm tắt ngày âm dương & giờ hoàng đạo',
                          style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                  VoiceReadButton(
                    speakId: 'home_almanac',
                    compact: true,
                    label: 'Nghe AI',
                    textBuilder: () {
                      final d = _almanac;
                      final hd = d.hoangDaoHours.map((h) => '${h.canChi} ${h.timeRange}').join(', ');
                      return '${d.weekdayName}, ngày ${d.solarDate.day} tháng ${d.solarDate.month} năm ${d.solarDate.year}. '
                          'Âm lịch là ngày ${d.lunarDate.day} tháng ${d.lunarDate.month} năm ${d.canChiYear}, '
                          'tháng ${d.canChiMonth}, ngày ${d.canChiDay}. '
                          'Đây là ${d.isHoangDaoDay ? "Ngày Hoàng đạo" : "Ngày Hắc đạo"}, ${d.truc.name}. '
                          'Tiết khí ${d.tietKhi}. '
                          'Các giờ hoàng đạo trong ngày: $hd. '
                          'Hướng xuất hành: Hỷ thần ${d.hyThan}, Tài thần ${d.taiThan}. '
                          'Danh ngôn hôm nay: ${d.quote}.';
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Quick Tools ("Đừng bỏ lỡ!")
            _sectionHeader('Tiện ích nổi bật', 'Đón lành - Tránh dữ'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 8,
              childAspectRatio: 0.92,
              children: [
                _quickTool(Icons.calendar_month, 'Lịch Tháng', () => widget.onNavigateTab(1)),
                _quickTool(Icons.event_available, 'Ngày Tốt Xấu', () => widget.onOpenCalendarDetail(_selectedDate)),
                _quickTool(Icons.stars_rounded, 'Lá Số Tử Vi', () => widget.onNavigateTab(2)),
                _quickTool(Icons.shield_moon_outlined, 'Xem Sao Hạn', () => widget.onNavigateTab(2)),
                _quickTool(Icons.straighten, 'Thước Lỗ Ban', () => widget.onNavigateTab(3)),
                _quickTool(Icons.explore_outlined, 'Hướng Nhà', () => widget.onNavigateTab(3)),
                _quickTool(Icons.calculate_outlined, 'Thần Số Học', () => widget.onNavigateTab(3)),
                _quickTool(Icons.menu_book_outlined, 'Văn Khấn', () => widget.onNavigateTab(4)),
              ],
            ),

            const SizedBox(height: 20),

            // Live Feed from lichngaytot.com
            _sectionHeader('Tin tức & Luận giải', 'Nguồn: lichngaytot.com'),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _filterChip('Nổi bật', '/'),
                  ...LichNgayTotService.allChannels.take(7).map(
                        (c) => _filterChip(c.title, c.path),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (_loadingArticles)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator(color: AppTheme.primaryRed)),
              )
            else if (_articles.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderGray),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Không thể tải bài viết từ lichngaytot.com.',
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                      onPressed: () => _loadArticles(_selectedChannelPath, refresh: true),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              )
            else ...[
              ..._articles.take(12).map(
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
              if (_selectedChannelPath != '/')
                OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryFeedScreen(
                        title: _channelTitle(_selectedChannelPath),
                        path: _selectedChannelPath,
                      ),
                    ),
                  ),
                  child: const Text('Xem tất cả bài viết'),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String subtitle) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppTheme.primaryRed,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDark,
          ),
        ),
        const Spacer(),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _quickTool(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderGray),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppTheme.blushPink,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppTheme.primaryRed, size: 20),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textDark,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String path) {
    final selected = _selectedChannelPath == path;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppTheme.primaryRed,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppTheme.textDark,
        ),
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? AppTheme.primaryRed : AppTheme.borderGray),
        onSelected: (_) => _loadArticles(path),
      ),
    );
  }
}
