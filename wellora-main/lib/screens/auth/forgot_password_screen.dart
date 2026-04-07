import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();

  @override
  void dispose() { _emailCtrl.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = context.read<AppState>();
    final ok = await state.sendReset(_emailCtrl.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/password-sent');
    } else {
      showSnack(context, state.error ?? 'Something went wrong', isError: true);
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 24),
              const WBackButton(),
              const SizedBox(height: 48),
              Center(
                child: Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(color: WColors.primaryLight, borderRadius: BorderRadius.circular(18)),
                  child: const Icon(Icons.lock_outline_rounded, color: WColors.primary, size: 32),
                ),
              ),
              const SizedBox(height: 32),
              Text('Forgot Password?', style: WText.h1()),
              const SizedBox(height: 12),
              Text(
                "No worries! Enter your email address and we'll send you a reset link.",
                style: WText.bodyR(), maxLines: 3,
              ),
              const SizedBox(height: 40),
              WInput(
                label: 'Email address',
                hint: 'john@example.com',
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter your email';
                  if (!v.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              WButton(label: 'Send Reset Link', loading: state.loading, onPressed: _submit, showArrow: false),
            ]),
          ),
        ),
      ),
    );
  }
}

// ── Email Sent Confirmation ──────────────────────────────────────────────────
class PasswordSentScreen extends StatelessWidget {
  const PasswordSentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(children: [
            const Spacer(),
            Container(
              width: 100, height: 100,
              decoration: const BoxDecoration(color: WColors.primaryLight, shape: BoxShape.circle),
              child: const Icon(Icons.mark_email_read_outlined, color: WColors.primary, size: 50),
            ),
            const SizedBox(height: 24),
            Text('Check your email!', style: WText.h2(), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              "We've sent a password reset link to your email address. Check your inbox and follow the instructions.",
              style: WText.bodyR(), textAlign: TextAlign.center,
            ),
            const Spacer(),
            WButton(
              label: 'Back to Login',
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false),
              showArrow: false,
            ),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}
