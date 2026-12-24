import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthResult {
  final bool success;
  final String message;

  const AuthResult({required this.success, required this.message});
}

class AuthService extends ChangeNotifier {
  static const _kEmail = 'auth_email';
  static const _kCookie = 'auth_cookie';
  static const String _baseUrl = 'https://lichngaytot.com';

  String _email = '';
  String _cookie = '';

  String get email => _email;
  String get sessionCookie => _cookie;
  bool get isLoggedIn => _email.isNotEmpty && _cookie.isNotEmpty;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _email = prefs.getString(_kEmail) ?? '';
    _cookie = prefs.getString(_kCookie) ?? '';
    notifyListeners();
  }

  Future<AuthResult> login(
    String email,
    String password, {
    bool rememberMe = true,
  }) async {
    try {
      final resp = await http.post(
        Uri.parse('$_baseUrl/user/login'),
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
          'X-Requested-With': 'XMLHttpRequest',
          'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
          'Origin': _baseUrl,
          'Referer': '$_baseUrl/',
        },
        body: {
          'CustomerMail': email.trim(),
          'CustomerPassword': password,
          'RememberMe': rememberMe ? 'true' : 'false',
        },
      ).timeout(const Duration(seconds: 15));

      if (resp.statusCode != 200) {
        return AuthResult(
          success: false,
          message: 'Máy chủ phản hồi lỗi (${resp.statusCode}). Vui lòng thử lại.',
        );
      }

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final status = data['Status'] == true;
      final retval = (data['Retval'] as String? ?? '').trim();

      if (!status) {
        return AuthResult(
          success: false,
          message: retval.isNotEmpty ? retval : 'Email hoặc mật khẩu không đúng.',
        );
      }

      final rawCookie = resp.headers['set-cookie'] ?? '';
      final parsedCookie = _extractCookiePairs(rawCookie);

      _email = email.trim();
      _cookie = parsedCookie.isNotEmpty ? parsedCookie : 'logged_in=1';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kEmail, _email);
      await prefs.setString(_kCookie, _cookie);
      notifyListeners();

      return AuthResult(
        success: true,
        message: retval.isNotEmpty ? retval : 'Đăng nhập thành công!',
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Không thể kết nối tới lichngaytot.com. Vui lòng kiểm tra mạng.',
      );
    }
  }

  Future<AuthResult> forgotPassword(String email) async {
    try {
      final resp = await http.post(
        Uri.parse('$_baseUrl/user/forgot-password-post'),
        headers: const {
          'User-Agent':
              'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Mobile Safari/537.36',
          'X-Requested-With': 'XMLHttpRequest',
          'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
          'Origin': _baseUrl,
          'Referer': '$_baseUrl/',
        },
        body: {'EmailForgotPassword': email.trim()},
      ).timeout(const Duration(seconds: 15));

      if (resp.statusCode != 200) {
        return AuthResult(
          success: false,
          message: 'Lỗi máy chủ (${resp.statusCode}).',
        );
      }

      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      final status = data['Status'] == true;
      final retval = (data['Retval'] as String? ?? '').trim();
      return AuthResult(
        success: status,
        message: retval.isNotEmpty
            ? retval
            : (status
                ? 'Đã gửi hướng dẫn khôi phục mật khẩu tới email của bạn.'
                : 'Không thể gửi yêu cầu khôi phục mật khẩu.'),
      );
    } catch (_) {
      return const AuthResult(
        success: false,
        message: 'Không thể kết nối tới lichngaytot.com.',
      );
    }
  }

  Future<void> logout() async {
    _email = '';
    _cookie = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kEmail);
    await prefs.remove(_kCookie);
    notifyListeners();
  }

  static String _extractCookiePairs(String setCookieHeader) {
    if (setCookieHeader.isEmpty) return '';
    final parts = setCookieHeader.split(',');
    final List<String> pairs = [];
    for (final part in parts) {
      final firstSegment = part.split(';').first.trim();
      if (firstSegment.contains('=') &&
          !firstSegment.toLowerCase().startsWith('expires=')) {
        pairs.add(firstSegment);
      }
    }
    return pairs.join('; ');
  }
}
