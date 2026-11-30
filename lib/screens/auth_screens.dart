import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../data/mock_data.dart';
import '../services/auth_service.dart';
import '../services/card_service.dart';
import '../models/user.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7955C8), Color(0xFFB391ED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
              ),
              child: const Icon(
                Icons.card_giftcard_rounded,
                color: AppTheme.plum,
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'CardMaker',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tạo thiệp theo phong cách của bạn',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 30),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, this.authService, this.cardRepository});

  final AuthService? authService;
  final CardRepository? cardRepository;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _authService;
  StreamSubscription<CardMakerUser?>? _subscription;
  CardMakerUser? _user;
  Object? _error;
  bool _loading = true;
  bool _hasAuthenticated = false;
  bool _showOnboarding = true;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? FirebaseAuthService();
    _user = _authService.getCurrentUser();
    if (_user != null) {
      _loading = false;
      _hasAuthenticated = true;
      _showOnboarding = false;
    }
    _listenToAuth();
  }

  void _listenToAuth() {
    _subscription?.cancel();
    _subscription = _authService.authStateChanges().listen(
      (user) {
        if (!mounted) return;
        setState(() {
          _user = user;
          _loading = false;
          _error = null;
          if (user != null) {
            _hasAuthenticated = true;
            _showOnboarding = false;
          }
        });
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _error = error;
        });
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SplashScreen();
    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 42),
                const SizedBox(height: 12),
                const Text('Không thể kiểm tra phiên đăng nhập.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _loading = true;
                      _error = null;
                    });
                    _listenToAuth();
                  },
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    if (_user != null) {
      return MainShell(
        user: _user!,
        authService: _authService,
        cardRepository: widget.cardRepository,
      );
    }
    if (!_hasAuthenticated && _showOnboarding) {
      return OnboardingScreen(
        onContinue: () => setState(() => _showOnboarding = false),
      );
    }
    return LoginScreen(authService: _authService);
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final pager = PageController();
  int page = 0;
  final data = [
    (
      'Thiết kế thiệp dễ dàng',
      'Tạo những tấm thiệp độc đáo chỉ với vài thao tác đơn giản.',
      '🎨',
    ),
    (
      'Thỏa sức sáng tạo',
      'Thêm văn bản, hình ảnh và nhãn dán để tạo phong cách riêng.',
      '✨',
    ),
    (
      'Chia sẻ khoảnh khắc',
      'Lưu và chia sẻ những tấm thiệp của bạn với mọi người.',
      '💌',
    ),
  ];
  void go() => widget.onContinue();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: go, child: const Text('Bỏ qua')),
            ),
            Expanded(
              child: PageView.builder(
                controller: pager,
                onPageChanged: (v) => setState(() => page = v),
                itemCount: 3,
                itemBuilder: (context, i) => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: templates[i].colors),
                        borderRadius: BorderRadius.circular(80),
                      ),
                      child: Center(
                        child: Text(
                          data[i].$3,
                          style: const TextStyle(fontSize: 100),
                        ),
                      ),
                    ),
                    const SizedBox(height: 42),
                    Text(
                      data[i].$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      data[i].$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.all(4),
                  width: page == i ? 22 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: page == i ? AppTheme.plum : const Color(0xFFD9D5E3),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: () {
                  if (page < 2) {
                    pager.nextPage(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    );
                  } else {
                    go();
                  }
                },
                child: Text(page == 2 ? 'Bắt đầu' : 'Tiếp theo'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.authService});

  final AuthService authService;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  final pass = TextEditingController();
  bool obscure = true, remember = true, submitting = false;

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> enter() async {
    if (submitting || !form.currentState!.validate()) return;
    setState(() => submitting = true);
    try {
      await widget.authService.setRememberSignIn(remember);
      await widget.authService.signIn(email: email.text, password: pass.text);
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on AuthServiceException catch (error) {
      if (mounted) _message(context, error.message);
    } catch (_) {
      if (mounted) {
        _message(context, 'Không thể đăng nhập. Hãy kiểm tra mạng và thử lại.');
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> googleLogin() async {
    if (submitting) return;
    setState(() => submitting = true);
    try {
      await widget.authService.setRememberSignIn(remember);
      await widget.authService.signInGoogle();
    } catch (error) {
      if (mounted) _message(context, error.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  Future<void> resetPassword() async {
    if (submitting) return;
    setState(() => submitting = true);
    try {
      await widget.authService.resetPassword(email.text);
      if (mounted) {
        _message(
          context,
          'Nếu email có tài khoản, hãy kiểm tra thư đặt lại mật khẩu.',
        );
      }
    } catch (error) {
      if (mounted) _message(context, error.toString());
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _BrandMark(),
                  const SizedBox(height: 30),
                  const Text(
                    'Chào mừng trở lại!',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng nhập để tiếp tục sáng tạo',
                    style: TextStyle(color: AppTheme.muted),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Email',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'ten@email.com',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: _emailValidator,
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Mật khẩu',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: pass,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      hintText: 'Nhập mật khẩu',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: () => setState(() => obscure = !obscure),
                        icon: Icon(
                          obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (v) => v == null || v.isEmpty
                        ? 'Vui lòng nhập mật khẩu'
                        : null,
                  ),
                  Row(
                    children: [
                      if (kIsWeb)
                        Checkbox(
                          value: remember,
                          onChanged: (v) =>
                              setState(() => remember = v ?? false),
                        ),
                      const Expanded(
                        child: Text(
                          kIsWeb
                              ? 'Ghi nhớ đăng nhập'
                              : 'Giữ phiên đến khi đăng xuất',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: submitting ? null : resetPassword,
                        child: const Text('Quên mật khẩu?'),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: submitting ? null : enter,
                      child: submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Đăng nhập'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const _OrDivider(),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: submitting ? null : googleLogin,
                      icon: const Icon(Icons.g_mobiledata, size: 28),
                      label: const Text('Tiếp tục với Google'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        const Text('Chưa có tài khoản? '),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RegisterScreen(
                                authService: widget.authService,
                              ),
                            ),
                          ),
                          child: const Text('Đăng ký'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.authService});

  final AuthService authService;
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final pass = TextEditingController();
  final confirm = TextEditingController();
  bool hide = true, submitting = false;

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    pass.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (submitting || !form.currentState!.validate()) return;
    setState(() => submitting = true);
    try {
      await widget.authService.signUp(
        fullName: name.text,
        email: email.text,
        password: pass.text,
      );
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } on AuthServiceException catch (error) {
      if (mounted) _message(context, error.message);
    } catch (_) {
      if (mounted) {
        _message(context, 'Không thể tạo tài khoản. Hãy thử lại sau.');
      }
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tạo tài khoản',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bắt đầu tạo nên những tấm thiệp của riêng bạn.',
                style: TextStyle(color: AppTheme.muted),
              ),
              const SizedBox(height: 28),
              _field('Họ và tên', name, Icons.person_outline),
              const SizedBox(height: 15),
              _field(
                'Email',
                email,
                Icons.mail_outline,
                type: TextInputType.emailAddress,
                validator: _emailValidator,
              ),
              const SizedBox(height: 15),
              _field(
                'Mật khẩu',
                pass,
                Icons.lock_outline,
                hide: hide,
                toggle: () => setState(() => hide = !hide),
                validator: (value) => value == null || value.isEmpty
                    ? 'Vui lòng nhập mật khẩu'
                    : value.length < 8
                    ? 'Mật khẩu cần có ít nhất 8 ký tự'
                    : null,
              ),
              const SizedBox(height: 15),
              _field(
                'Xác nhận mật khẩu',
                confirm,
                Icons.lock_outline,
                hide: hide,
                validator: (v) => v == null || v.isEmpty
                    ? 'Vui lòng xác nhận mật khẩu'
                    : v != pass.text
                    ? 'Mật khẩu chưa khớp'
                    : null,
              ),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: submitting ? null : _register,
                  child: submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Đăng ký'),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Wrap(
                  children: [
                    const Text('Đã có tài khoản? '),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Đăng nhập'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _field(
  String label,
  TextEditingController controller,
  IconData icon, {
  TextInputType? type,
  bool hide = false,
  VoidCallback? toggle,
  String? Function(String?)? validator,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    const SizedBox(height: 8),
    TextFormField(
      controller: controller,
      keyboardType: type,
      obscureText: hide,
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon),
        suffixIcon: toggle == null
            ? null
            : IconButton(
                onPressed: toggle,
                icon: Icon(
                  hide
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
      ),
      validator:
          validator ??
          (v) => v == null || v.trim().isEmpty ? 'Vui lòng nhập $label' : null,
    ),
  ],
);

class _BrandMark extends StatelessWidget {
  const _BrandMark();
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.plum,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.card_giftcard, color: Colors.white),
      ),
      const SizedBox(width: 12),
      const Text(
        'CardMaker',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 20,
          color: AppTheme.ink,
        ),
      ),
    ],
  );
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: Divider()),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: Text('hoặc', style: TextStyle(color: AppTheme.muted)),
      ),
      Expanded(child: Divider()),
    ],
  );
}

void _message(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );

String? _emailValidator(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Vui lòng nhập email';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(email)) {
    return 'Email không hợp lệ';
  }
  return null;
}
