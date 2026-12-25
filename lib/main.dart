import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'screens/ai_tu_vi_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/home_screen.dart';
import 'screens/phong_thuy_screen.dart';
import 'screens/tu_vi_screen.dart';
import 'services/app_update_service.dart';
import 'services/auth_service.dart';
import 'services/lichngaytot_service.dart';
import 'services/user_profile_service.dart';
import 'services/voice_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profileService = UserProfileService();
  final authService = AuthService();
  await Future.wait([
    profileService.load(),
    authService.load(),
    VoiceService.instance.loadSettings(),
  ]);
  LichNgayTotService.sessionCookie = authService.sessionCookie;
  authService.addListener(() {
    LichNgayTotService.sessionCookie = authService.sessionCookie;
  });
  runApp(LichNgayTotApp(profileService: profileService, authService: authService));
}

class LichNgayTotApp extends StatelessWidget {
  final UserProfileService profileService;
  final AuthService authService;

  const LichNgayTotApp({
    super.key,
    required this.profileService,
    required this.authService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tử Vi Phong Thuỷ',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: MainShell(profileService: profileService, authService: authService),
    );
  }
}

class MainShell extends StatefulWidget {
  final UserProfileService profileService;
  final AuthService authService;

  const MainShell({
    super.key,
    required this.profileService,
    required this.authService,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = 0;
  DateTime _calendarFocusDate = DateTime.now();
  int _calendarSubTab = 0;

  @override
  void initState() {
    super.initState();
    _checkUpdatesOnLaunch();
  }

  Future<void> _checkUpdatesOnLaunch() async {
    final info = await AppUpdateService.checkForUpdate();
    if (mounted && info != null && info.hasUpdate) {
      await AppUpdateService.showUpdateDialog(context, info);
    }
  }

  void _openCalendarDetail(DateTime date) {
    setState(() {
      _calendarFocusDate = date;
      _calendarSubTab = 1;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        profileService: widget.profileService,
        authService: widget.authService,
        onNavigateTab: (idx) => setState(() {
          _calendarSubTab = 0;
          _tabIndex = idx;
        }),
        onOpenCalendarDetail: _openCalendarDetail,
      ),
      CalendarScreen(
        initialDate: _calendarFocusDate,
        initialSubTab: _calendarSubTab,
      ),
      TuViScreen(profileService: widget.profileService),
      AiTuViScreen(
        profileService: widget.profileService,
        authService: widget.authService,
      ),
      PhongThuyScreen(profileService: widget.profileService),
      ExploreScreen(
        profileService: widget.profileService,
        authService: widget.authService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Lịch',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Tử Vi',
          ),
          NavigationDestination(
            icon: Icon(Icons.psychology_outlined),
            selectedIcon: Icon(Icons.psychology),
            label: 'AI Tử Vi',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Phong Thủy',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Khám Phá',
          ),
        ],
      ),
    );
  }
}
