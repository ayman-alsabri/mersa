import 'package:flutter/material.dart';

import '../core/api_service.dart';
import '../widgets/app_card.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.onSignedIn});

  final VoidCallback onSignedIn;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late TabController _controller;
  final _loginKey = GlobalKey<FormState>();
  final _registerKey = GlobalKey<FormState>();
  bool _loading = false;

  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    _loginEmail.dispose();
    _loginPassword.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_loginKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await ApiService.login(
        email: _loginEmail.text.trim(),
        password: _loginPassword.text,
      );
      widget.onSignedIn();
    } catch (_) {
      _showError('تعذر تسجيل الدخول');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleRegister() async {
    if (!_registerKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await ApiService.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );
      widget.onSignedIn();
    } catch (_) {
      _showError('تعذر إنشاء الحساب');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'مرسى',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'رحلتك البحرية الذكية تبدأ هنا. حساب واحد لكل خدمات مرسى وسندباد.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: onPrimary.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TabBar(
                      controller: _controller,
                      labelColor: theme.colorScheme.primary,
                      unselectedLabelColor: theme.hintColor,
                      indicatorColor: theme.colorScheme.primary,
                      tabs: const [
                        Tab(text: 'تسجيل الدخول'),
                        Tab(text: 'إنشاء حساب'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 340,
                      child: TabBarView(
                        controller: _controller,
                        children: [_buildLogin(), _buildRegister()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogin() {
    return SingleChildScrollView(
      child: Form(
        key: _loginKey,
        child: Column(
          children: [
            const SizedBox(height: 12),
            TextFormField(
              controller: _loginEmail,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
              validator: (value) => value == null || !value.contains('@')
                  ? 'بريد غير صالح'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _loginPassword,
              decoration: const InputDecoration(labelText: 'كلمة المرور'),
              obscureText: true,
              validator: (value) => value != null && value.length >= 6
                  ? null
                  : '6 أحرف على الأقل',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _handleLogin,
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('دخول'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegister() {
    return SingleChildScrollView(
      child: Form(
        key: _registerKey,
        child: Column(
          children: [
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'الاسم الكامل'),
              validator: (value) =>
                  value == null || value.isEmpty ? 'الاسم مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
              validator: (value) => value == null || !value.contains('@')
                  ? 'بريد غير صالح'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'كلمة المرور'),
              obscureText: true,
              validator: (value) => value != null && value.length >= 6
                  ? null
                  : '6 أحرف على الأقل',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _handleRegister,
                child: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('إنشاء حساب'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
