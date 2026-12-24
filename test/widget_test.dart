import 'package:flutter_test/flutter_test.dart';
import 'package:lich_ngay_tot/main.dart';
import 'package:lich_ngay_tot/services/auth_service.dart';
import 'package:lich_ngay_tot/services/user_profile_service.dart';

void main() {
  testWidgets('LichNgayTotApp smoke test', (WidgetTester tester) async {
    final profileService = UserProfileService();
    final authService = AuthService();
    await tester.pumpWidget(
      LichNgayTotApp(profileService: profileService, authService: authService),
    );
    expect(find.text('LịchNgàyTỐT'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Trang chủ'), findsOneWidget);
  });
}
