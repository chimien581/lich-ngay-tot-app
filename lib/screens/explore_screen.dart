import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../services/app_update_service.dart';
import '../services/auth_service.dart';
import '../services/lichngaytot_service.dart';
import '../services/user_profile_service.dart';
import '../widgets/birth_profile_dialog.dart';
import '../widgets/voice_read_button.dart';
import 'category_feed_screen.dart';
import 'login_screen.dart';

class ExploreScreen extends StatelessWidget {
  final UserProfileService profileService;
  final AuthService authService;

  const ExploreScreen({
    super.key,
    required this.profileService,
    required this.authService,
  });

  static const List<Map<String, String>> _zodiacSigns = [
    {'name': 'Bạch Dương', 'date': '21/3 - 19/4', 'icon': '♈'},
    {'name': 'Kim Ngưu', 'date': '20/4 - 20/5', 'icon': '♉'},
    {'name': 'Song Tử', 'date': '21/5 - 21/6', 'icon': '♊'},
    {'name': 'Cự Giải', 'date': '22/6 - 22/7', 'icon': '♋'},
    {'name': 'Sư Tử', 'date': '23/7 - 22/8', 'icon': '♌'},
    {'name': 'Xử Nữ', 'date': '23/8 - 22/9', 'icon': '♍'},
    {'name': 'Thiên Bình', 'date': '23/9 - 23/10', 'icon': '♎'},
    {'name': 'Bọ Cạp', 'date': '24/10 - 21/11', 'icon': '♏'},
    {'name': 'Nhân Mã', 'date': '22/11 - 21/12', 'icon': '♐'},
    {'name': 'Ma Kết', 'date': '22/12 - 19/1', 'icon': '♑'},
    {'name': 'Bảo Bình', 'date': '20/1 - 18/2', 'icon': '♒'},
    {'name': 'Song Ngư', 'date': '19/2 - 20/3', 'icon': '♓'},
  ];

  static const List<Map<String, String>> _offlinePrayers = [
    {
      'title': 'Văn khấn Mùng 1 & Ngày Rằm (Gia tiên)',
      'body': 'Nam mô A Di Đà Phật! (3 lần)\n\n'
          'Con lạy chín phương Trời, mười phương Chư Phật, Chư Phật mười phương.\n'
          'Con kính lạy Hoàng thiên Hậu thổ chư vị Tôn thần.\n'
          'Con kính lạy ngài Bản cảnh Thành hoàng, ngài Bản xứ Thổ địa, ngài Bản gia Táo quân cùng chư vị Tôn thần.\n'
          'Con kính lạy Tổ tiên, Hiển khảo, Hiển tỷ, chư vị Hương linh (nếu bố mẹ còn sống thì thay bằng Tổ khảo, Tổ tỷ).\n\n'
          'Tín chủ (chúng) con là: ... Ngụ tại: ...\n'
          'Hôm nay là ngày mùng 1 (hoặc ngày Rằm) tháng ... năm ...\n'
          'Tín chủ con thành tâm sửa biện hương hoa, lễ vật, trà quả, thắp nén tâm hương dâng lên trước án.\n'
          'Kính mời chư vị Tôn thần và Gia tiên nội ngoại giáng lâm trước án, chứng giám lòng thành, thụ hưởng lễ vật.\n'
          'Phù hộ độ trì cho toàn gia chúng con luôn được mạnh khỏe, bình an, vạn sự tốt lành, tài lộc hanh thông.\n\n'
          'Chúng con lễ bạc tâm thành, cúi xin được phù hộ độ trì. Nam mô A Di Đà Phật! (3 lần)',
    },
    {
      'title': 'Văn khấn Thần Tài - Thổ Địa (Mùng 10 / Hàng ngày)',
      'body': 'Nam mô A Di Đà Phật! (3 lần)\n\n'
          'Con lạy chín phương Trời, mười phương Chư Phật, Chư Phật mười phương.\n'
          'Kính lạy ngài Hoàng Thiên Hậu Thổ chư vị Tôn thần.\n'
          'Con kính lạy ngài Đông Trù Tư mệnh Táo phủ Thần quân.\n'
          'Con kính lạy Thần Tài vị tiền. Con kính lạy các ngài Thần linh, Thổ địa cai quản trong xứ này.\n\n'
          'Tín chủ con là: ... Ngụ tại: ...\n'
          'Hôm nay là ngày ... tháng ... năm ...\n'
          'Tín chủ thành tâm sửa biện hương hoa, lễ vật, kim ngân, trà quả, dâng lên trước án Thần Tài.\n'
          'Cúi xin Thần Tài thương xót tín chủ, giáng lâm trước án, chứng giám lòng thành, thụ hưởng lễ vật, phù trì tín chủ chúng con an ninh khang thái, vạn sự tốt lành, gia đạo hưng long, buôn bán hanh thông, tài lộc tăng tiến.\n\n'
          'Nam mô A Di Đà Phật! (3 lần)',
    },
    {
      'title': 'Văn khấn Khai Trương Cửa Hàng / Công Ty',
      'body': 'Nam mô A Di Đà Phật! (3 lần)\n\n'
          'Con kính lạy Quan Đương niên Hành khiển Thái tuế đức Tôn thần.\n'
          'Các ngài Bản cảnh Thành hoàng chư vị Đại vương.\n'
          'Các ngài Ngũ phương, Ngũ thổ, Long mạch, Tài thần, Định phúc Táo quân.\n\n'
          'Hôm nay là ngày ... tháng ... năm ..., tín chủ con là ... hiện ngụ tại ...\n'
          'Thành tâm sắm sửa lễ vật, hương hoa, trà quả, thắp nén tâm hương dâng lên trước án, kính cáo chư vị Tôn thần.\n'
          'Nay tín chủ con chọn được ngày lành tháng tốt, kính xin làm lễ Khai trương cửa hàng / công ty tại ...\n'
          'Cúi xin chư vị Tôn thần chứng giám, phù hộ độ trì cho việc kinh doanh được thuận buồm xuôi gió, khách hàng tấp nập, tài lộc dồi dào, vạn sự cát tường.\n\n'
          'Nam mô A Di Đà Phật! (3 lần)',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Khám Phá & Tiện Ích')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Account Login Card (lichngaytot.com)
          AnimatedBuilder(
            animation: authService,
            builder: (ctx, _) {
              final loggedIn = authService.isLoggedIn;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderGray),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: loggedIn ? AppTheme.goodBg : AppTheme.blushPink,
                      child: Icon(
                        loggedIn ? Icons.verified_user : Icons.login,
                        color: loggedIn ? AppTheme.goodGreen : AppTheme.primaryRed,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loggedIn ? 'Tài khoản LịchNgàyTỐT' : 'Đăng nhập LịchNgàyTỐT',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                          Text(
                            loggedIn ? authService.email : 'Kết nối tài khoản từ lichngaytot.com',
                            style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    if (loggedIn)
                      OutlinedButton(
                        onPressed: () => authService.logout(),
                        child: const Text('Đăng xuất', style: TextStyle(color: AppTheme.primaryRed)),
                      )
                    else
                      FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LoginScreen(authService: authService)),
                        ),
                        child: const Text('Đăng nhập'),
                      ),
                  ],
                ),
              );
            },
          ),

          // Profile Card
          AnimatedBuilder(
            animation: profileService,
            builder: (ctx, _) {
              final p = profileService.profile;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.blushPink,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.blushBorder),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.person),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.isConfigured
                                ? (p.name.isNotEmpty ? p.name : 'Hồ sơ cá nhân')
                                : 'Chưa cài đặt ngày sinh',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                          ),
                          Text(
                            p.isConfigured
                                ? '${p.birthDate!.day}/${p.birthDate!.month}/${p.birthDate!.year} • ${p.isMale ? "Nam" : "Nữ"}'
                                : 'Cập nhật để cá nhân hóa tử vi & phong thủy',
                            style: const TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
                      onPressed: () => showBirthProfileDialog(context, profileService),
                      child: Text(p.isConfigured ? 'Sửa' : 'Cài đặt'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),

          // 12 Cung Hoàng Đạo
          const Text('12 Cung Hoàng Đạo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          SizedBox(
            height: 82,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _zodiacSigns.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final z = _zodiacSigns[i];
                return InkWell(
                  onTap: () => Navigator.push(
                    ctx,
                    MaterialPageRoute(
                      builder: (_) => const CategoryFeedScreen(
                        title: 'Cung Hoàng Đạo',
                        path: '/cung-hoang-dao.html',
                      ),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 84,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderGray),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(z['icon']!, style: const TextStyle(fontSize: 22, color: AppTheme.primaryRed)),
                        const SizedBox(height: 2),
                        Text(z['name']!, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                        Text(z['date']!, style: const TextStyle(fontSize: 9.5, color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Văn khấn cổ truyền (Offline + Online)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Văn Khấn Cổ Truyền', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryFeedScreen(
                      title: 'Văn Khấn Cổ Truyền',
                      path: '/van-khan-co-truyen.html',
                    ),
                  ),
                ),
                child: const Text('Xem thêm online'),
              ),
            ],
          ),
          ..._offlinePrayers.map(
            (pr) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: AppTheme.borderGray),
                ),
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.blushPink,
                  child: Icon(Icons.menu_book, color: AppTheme.primaryRed, size: 20),
                ),
                title: Text(pr['title']!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(pr['title']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          VoiceReadButton(
                            speakId: 'prayer_${pr['title']}',
                            compact: true,
                            label: 'Nghe AI đọc văn khấn',
                            textBuilder: () => '${pr['title']}. ${pr['body']}',
                          ),
                          const SizedBox(height: 10),
                          Text(pr['body']!, style: const TextStyle(fontSize: 14, height: 1.5)),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Đóng')),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // All 12 Website Channels
          const Text('Tất Cả Chuyên Mục (lichngaytot.com)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: LichNgayTotService.allChannels.length,
            itemBuilder: (ctx, i) {
              final c = LichNgayTotService.allChannels[i];
              return InkWell(
                onTap: () => Navigator.push(
                  ctx,
                  MaterialPageRoute(builder: (_) => CategoryFeedScreen(title: c.title, path: c.path)),
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderGray),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        c.title,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppTheme.primaryRed),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.subtitle,
                        style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // App Update Card (GitHub Releases)
          _AppUpdateCard(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _AppUpdateCard extends StatefulWidget {
  @override
  State<_AppUpdateCard> createState() => _AppUpdateCardState();
}

class _AppUpdateCardState extends State<_AppUpdateCard> {
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    final info = await AppUpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() => _checking = false);

    if (info == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể kiểm tra cập nhật. Vui lòng thử lại sau.')),
      );
      return;
    }

    if (info.hasUpdate) {
      await AppUpdateService.showUpdateDialog(context, info);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bạn đang sử dụng phiên bản mới nhất (v${AppUpdateService.currentVersion}).'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppTheme.iceBlue,
            child: Icon(Icons.system_update_alt, color: AppTheme.primaryRed, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cập nhật ứng dụng',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                Text(
                  'Phiên bản hiện tại: v${AppUpdateService.currentVersion} (GitHub Releases)',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: _checking ? null : _check,
            child: _checking
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Kiểm tra', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
