import 'package:flutter/material.dart';
import '../core/lunar_calendar.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/article_card.dart';
import 'article_detail_screen.dart';
import 'category_feed_screen.dart';
import 'lichngaytot_web_tool_screen.dart';

class _TuViMenuItem {
  final String title;
  final String subtitle;
  final String path;
  final IconData icon;
  final bool isArticleFeed;
  final bool isSingleArticle;

  const _TuViMenuItem({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.icon,
    this.isArticleFeed = false,
    this.isSingleArticle = false,
  });
}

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

  static const List<_TuViMenuItem> _tuViItems = [
    _TuViMenuItem(
      title: 'Tử vi hàng ngày 12 con giáp',
      subtitle: 'Cập nhật mỗi ngày theo tuổi',
      path: '/boi-vui-12-con-giap-c277-p0.html',
      icon: Icons.today,
      isArticleFeed: true,
    ),
    _TuViMenuItem(
      title: 'Tử vi năm 2027',
      subtitle: 'Toàn cảnh 12 con giáp 2027',
      path: '/tu-vi-2027-cua-12-con-giap-304-236333.html',
      icon: Icons.calendar_today,
      isSingleArticle: true,
    ),
    _TuViMenuItem(
      title: 'Lấy Lá Số Tử Vi',
      subtitle: 'Theo ngày, tháng, năm, giờ sinh',
      path: '/la-so-tu-vi.html',
      icon: Icons.grid_on_rounded,
    ),
    _TuViMenuItem(
      title: 'Vận trình năm',
      subtitle: 'Tra cứu vận hạn theo năm sinh',
      path: '/van-trinh-nam.html',
      icon: Icons.timeline,
    ),
    _TuViMenuItem(
      title: 'Tử vi tháng',
      subtitle: 'Luận giải chi tiết từng tháng',
      path: '/van-trinh-thang.html',
      icon: Icons.date_range,
    ),
    _TuViMenuItem(
      title: 'Tử vi trọn đời',
      subtitle: 'Tra cứu theo năm sinh & giới tính',
      path: '/tu-vi-tron-doi.html',
      icon: Icons.all_inclusive,
    ),
    _TuViMenuItem(
      title: 'Xem sao hạn',
      subtitle: 'Sao chiếu mệnh & cách cúng giải hạn',
      path: '/xem-sao-han.html',
      icon: Icons.stars,
    ),
    _TuViMenuItem(
      title: 'Xông đất',
      subtitle: 'Chọn tuổi xông nhà đầu năm',
      path: '/xong-dat.html',
      icon: Icons.door_front_door_outlined,
    ),
    _TuViMenuItem(
      title: 'Tính tuổi theo năm sinh',
      subtitle: 'Tính tuổi âm, tuổi dương, mệnh',
      path: '/cach-tinh-tuoi-theo-nam-sinh.html',
      icon: Icons.calculate_outlined,
    ),
    _TuViMenuItem(
      title: 'Kiến thức tử vi',
      subtitle: 'Hệ thống chính tinh & phụ tinh',
      path: '/kien-thuc-tu-vi-c579-p0.html',
      icon: Icons.menu_book_outlined,
      isArticleFeed: true,
    ),
    _TuViMenuItem(
      title: 'Con số may mắn',
      subtitle: 'Con số hợp mệnh hàng ngày',
      path: '/con-so-may-may-hom-nay-c796-p0.html',
      icon: Icons.looks_one_outlined,
      isArticleFeed: true,
    ),
    _TuViMenuItem(
      title: 'Đặt tên cho con',
      subtitle: 'Đặt tên hợp tuổi bố mẹ & ngũ hành',
      path: '/dat-ten-c330-p0.html',
      icon: Icons.child_care,
      isArticleFeed: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadArticles();
  }

  @override
  void dispose() {
    _tabController.dispose();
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

  void _openItem(_TuViMenuItem item) {
    if (item.isSingleArticle) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ArticleDetailScreen(
            article: ArticleItem(
              title: item.title,
              url: 'https://lichngaytot.com${item.path}',
              imageUrl: '',
              summary: item.subtitle,
              category: 'Tử Vi',
            ),
          ),
        ),
      );
    } else if (item.isArticleFeed) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CategoryFeedScreen(title: item.title, path: item.path),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LichNgayTotWebToolScreen(title: item.title, path: item.path),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tử Vi LịchNgàyTỐT', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
            Text('100% dữ liệu & tra cứu từ lichngaytot.com/tu-vi.html', style: TextStyle(fontSize: 10.5, color: Colors.white70)),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFFD875),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: '12 Công Cụ Tử Vi'),
            Tab(text: 'Tin Tử Vi & 12 Con Giáp'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildToolsHubTab(),
          _buildZodiacFeedTab(),
        ],
      ),
    );
  }

  Widget _buildToolsHubTab() {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryRed, AppTheme.darkRed],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryRed.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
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
                      '12 Công Cụ Tử Vi Chính Thống',
                      style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tra cứu theo ngày sinh, giờ sinh, tuổi trực tiếp từ lichngaytot.com — không quảng cáo.',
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
          itemCount: _tuViItems.length,
          itemBuilder: (ctx, i) {
            final item = _tuViItems[i];
            return InkWell(
              onTap: () => _openItem(item),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderGray),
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
                            color: (item.isArticleFeed || item.isSingleArticle)
                                ? AppTheme.iceBlue
                                : AppTheme.goodBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            (item.isArticleFeed || item.isSingleArticle) ? 'Bài viết' : 'Tra cứu',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: (item.isArticleFeed || item.isSingleArticle)
                                  ? const Color(0xFF1D4ED8)
                                  : AppTheme.goodGreen,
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

  Widget _buildZodiacFeedTab() {
    return Column(
      children: [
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
}
