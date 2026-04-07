import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _passFocus = FocusNode();

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose(); _passFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = context.read<AppState>();
    final ok = await state.login(
      email: _emailCtrl.text.trim(),
      password: _passCtrl.text,
    );
    if (!mounted) return;
    if (ok) {
      final u = state.user;
      if (u == null || !u.profileComplete) {
        Navigator.pushReplacementNamed(context, '/profile-setup');
      } else if (!u.goalSetup) {
        Navigator.pushReplacementNamed(context, '/goal-setup');
      } else {
        Navigator.pushReplacementNamed(context, '/main');
      }
    } else {
      showSnack(context, state.error ?? 'Login failed', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
              const SizedBox(height: 100),
              // Title
              Text('Login', style: WText.h1()),
              const SizedBox(height: 8),
              Text('Enter your credentials to continue',
                  style: WText.bodyR(), textAlign: TextAlign.center),
              const SizedBox(height: 48),
              // Email
              WInput(
                label: 'Email address',
                hint: 'john@example.com',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _passFocus.requestFocus(),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter your email';
                  if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Password
              WInput(
                label: 'Password',
                hint: '••••••••',
                controller: _passCtrl,
                isPassword: true,
                focusNode: _passFocus,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _login(),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Enter your password';
                  if (v.length < 6) return 'Minimum 6 characters';
                  return null;
                },
              ),
              const SizedBox(height: 4),
              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  child: Text('Forgot password?', style: WText.small(color: WColors.n500)),
                ),
              ),
              const SizedBox(height: 16),
              // Login button
              WButton(label: 'Login', loading: state.loading, onPressed: _login),
              const SizedBox(height: 8),
              TextButton(
                onPressed: state.loading
                    ? null
                    : () {
                        _emailCtrl.text = AppState.demoEmail;
                        _passCtrl.text = AppState.demoPassword;
                        _login();
                      },
                child: Text('Use demo account', style: WText.bodyR(color: WColors.n500)),
              ),
              const SizedBox(height: 24),
              const Divider(color: WColors.n300),
              const SizedBox(height: 24),
              // Sign up link
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text("Don't have an account? ", style: WText.bodyR()),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/register'),
                  child: Text('Sign up',
                      style: WText.bodyR(color: WColors.heading).copyWith(
                          decoration: TextDecoration.underline, fontWeight: FontWeight.w600)),
                ),
              ]),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ),
    );
  }
}
