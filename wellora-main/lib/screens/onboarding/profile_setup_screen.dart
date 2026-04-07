import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _dobCtrl    = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  String? _gender;
  String? _activity;

  static const _genders = ['Male','Female','Non-binary','Prefer not to say'];
  static const _activities = [
    'Sedentary (little/no exercise)',
    'Lightly active (1–3 days/week)',
    'Moderately active (3–5 days/week)',
    'Very active (6–7 days/week)',
    'Super active (athlete level)',
  ];

  @override
  void initState() {
    super.initState();
    final u = context.read<AppState>().user;
    if (u != null) { _nameCtrl.text = u.name; _phoneCtrl.text = u.phone; }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _dobCtrl.dispose();
    _heightCtrl.dispose(); _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state = context.read<AppState>();
    final existing = state.user!;
    final updated = existing.copyWith(
      name: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      gender: _gender,
      dateOfBirth: _dobCtrl.text.trim(),
      height: double.tryParse(_heightCtrl.text),
      weight: double.tryParse(_weightCtrl.text),
      activityLevel: _activity,
      profileComplete: true,
    );
    final ok = await state.saveProfile(updated);
    if (!mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, '/goal-setup');
    } else {
      showSnack(context, 'Failed to save. Try again.', isError: true);
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: WColors.primary)),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      _dobCtrl.text = '${picked.day.toString().padLeft(2,'0')}/${picked.month.toString().padLeft(2,'0')}/${picked.year}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 24),
              const WBackButton(),
              const SizedBox(height: 24),
              Text('Set up your\nProfile', style: WText.h1()),
              const SizedBox(height: 8),
              Text('Tell us about yourself to personalise your experience',
                  style: WText.small()),
              const SizedBox(height: 32),
              WInput(
                label: 'Full Name', hint: 'John Doe', controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              WInput(
                label: 'Phone Number', hint: '+91 98765 43210', controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              WDropdown<String>(
                label: 'Gender',
                value: _gender,
                items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g, style: WText.bodyR(color: WColors.heading)))).toList(),
                onChanged: (v) => setState(() => _gender = v),
              ),
              const SizedBox(height: 16),
              WInput(
                label: 'Date of Birth', hint: 'DD/MM/YYYY',
                controller: _dobCtrl, readOnly: true,
                onTap: _pickDate,
                suffixIcon: const Icon(Icons.calendar_today_outlined, color: WColors.n500, size: 20),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: WInput(
                  label: 'Height (cm)', hint: '170', controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                )),
                const SizedBox(width: 16),
                Expanded(child: WInput(
                  label: 'Weight (kg)', hint: '70', controller: _weightCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.done,
                )),
              ]),
              const SizedBox(height: 16),
              WDropdown<String>(
                label: 'Activity Level',
                value: _activity,
                items: _activities.map((a) => DropdownMenuItem(
                  value: a,
                  child: Text(a, style: WText.small(color: WColors.heading), overflow: TextOverflow.ellipsis),
                )).toList(),
                onChanged: (v) => setState(() => _activity = v),
              ),
              const SizedBox(height: 40),
              WButton(label: 'Continue', loading: state.loading, onPressed: _save),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ),
    );
  }
}
