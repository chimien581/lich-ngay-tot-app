import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final AuthService authService;

  const LoginScreen({super.key, required this.authService});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = true;
  bool _loading = false;
  String? _errorMsg;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final res = await widget.authService.login(
      _emailCtrl.text,
      _passCtrl.text,
      rememberMe: _rememberMe,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message), backgroundColor: AppTheme.goodGreen),
      );
      Navigator.pop(context, true);
    } else {
      setState(() => _errorMsg = res.message);
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final forgotCtrl = TextEditingController(text: _emailCtrl.text);
    bool sending = false;
    String? feedback;
    bool ok = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Quên mật khẩu', style: TextStyle(fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nhập email đã đăng ký trên lichngaytot.com để nhận hướng dẫn đặt lại mật khẩu.',
                style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: forgotCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email của bạn',
                  border: OutlineInputBorder(),
                ),
              ),
              if (feedback != null) ...[
                const SizedBox(height: 10),
                Text(
                  feedback!,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ok ? AppTheme.goodGreen : AppTheme.primaryRed,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryRed),
              onPressed: sending
                  ? null
                  : () async {
                      setDialogState(() {
                        sending = true;
                        feedback = null;
                      });
                      final r = await widget.authService.forgotPassword(forgotCtrl.text);
                      if (ctx.mounted) {
                        setDialogState(() {
                          sending = false;
                          ok = r.success;
                          feedback = r.message;
                        });
                      }
                    },
              child: sending
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Gửi yêu cầu'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng nhập LịchNgàyTỐT')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Brand Header
          Center(
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppTheme.blushPink,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Text('☯', style: TextStyle(fontSize: 34, color: AppTheme.primaryRed)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'LịchNgàyTỐT.com',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryRed,
                  ),
                ),
                const Text(
                  'Đăng nhập tài khoản thành viên website',
                  style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email *',
                    hintText: 'Email của bạn',
                    prefixIcon: const Icon(Icons.email_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (v) {
                    final s = (v ?? '').trim();
                    if (s.isEmpty) return 'Chưa nhập Địa chỉ Email (*)';
                    final emailRegex = RegExp(r'^[a-zA-Z0-9_\.-]+@([a-zA-Z0-9-]+\.)+[a-zA-Z]{2,6}$');
                    if (!emailRegex.hasMatch(s)) return 'Địa chỉ Email không đúng!';
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu *',
                    hintText: 'Mật khẩu',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (v) {
                    final s = v ?? '';
                    if (s.isEmpty) return 'Chưa nhập Mật khẩu (*)';
                    if (s.length < 6 || s.length > 15) {
                      return 'Mật khẩu phải có độ dài từ 6 đến 15 ký tự.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      activeColor: AppTheme.primaryRed,
                      onChanged: (v) => setState(() => _rememberMe = v ?? true),
                    ),
                    const Text('Ghi nhớ đăng nhập', style: TextStyle(fontSize: 13.5)),
                    const Spacer(),
                    TextButton(
                      onPressed: _showForgotPasswordDialog,
                      child: const Text(
                        'Quên mật khẩu?',
                        style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (_errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.badBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.badOrange.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      _errorMsg!,
                      style: const TextStyle(color: AppTheme.badOrange, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text(
                            'Đăng nhập',
                            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),
          const Divider(),
          const SizedBox(height: 12),
          Center(
            child: Column(
              children: [
                const Text(
                  'Chưa có tài khoản LịchNgàyTỐT?',
                  style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new, size: 17, color: AppTheme.primaryRed),
                  label: const Text(
                    'Đăng ký trên lichngaytot.com',
                    style: TextStyle(color: AppTheme.primaryRed, fontWeight: FontWeight.w700),
                  ),
                  onPressed: () => launchUrl(
                    Uri.parse('https://lichngaytot.com'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
