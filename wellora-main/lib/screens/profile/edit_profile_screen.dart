import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _nameCtrl   = TextEditingController();
  final _phoneCtrl  = TextEditingController();
  final _dobCtrl    = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  String? _gender;
  String? _activity;

  static const _genders    = ['Male','Female','Non-binary','Prefer not to say'];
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
    if (u == null) return;
    _nameCtrl.text   = u.name;
    _phoneCtrl.text  = u.phone;
    _dobCtrl.text    = u.dateOfBirth ?? '';
    _heightCtrl.text = u.height?.toString() ?? '';
    _weightCtrl.text = u.weight?.toString() ?? '';
    _gender   = u.gender;
    _activity = u.activityLevel;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _dobCtrl.dispose();
    _heightCtrl.dispose(); _weightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime init;
    try {
      final parts = _dobCtrl.text.split('/');
      init = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
    } catch (_) {
      init = DateTime.now().subtract(const Duration(days: 365 * 20));
    }
    final picked = await showDatePicker(
      context: context, initialDate: init,
      firstDate: DateTime(1940), lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: WColors.primary)),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      _dobCtrl.text = '${picked.day.toString().padLeft(2,'0')}/${picked.month.toString().padLeft(2,'0')}/${picked.year}';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final state   = context.read<AppState>();
    final updated = state.user!.copyWith(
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
      showSnack(context, 'Profile updated!');
      Navigator.pop(context);
    } else {
      showSnack(context, 'Failed to save. Try again.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user  = state.user;
    final name  = user?.name ?? 'U';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: const WBackButton(),
        leadingWidth: 72,
        actions: [
          TextButton(
            onPressed: state.loading ? null : _save,
            child: Text('Save', style: WText.bodyM(color: WColors.primary)),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(children: [
              const SizedBox(height: 16),
              // Avatar
              Stack(alignment: Alignment.bottomRight, children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: WColors.primaryLight,
                  backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
                  child: user?.photoUrl == null
                      ? Text(initial, style: WText.h1(color: WColors.primary).copyWith(fontSize: 36))
                      : null,
                ),
                Container(width: 30, height: 30,
                    decoration: BoxDecoration(color: WColors.primary, shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 14)),
              ]),
              const SizedBox(height: 24),
              WInput(
                label: 'Full Name', hint: 'John Doe', controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              WInput(
                label: 'Phone Number', hint: '+91 98765 43210', controller: _phoneCtrl,
                keyboardType: TextInputType.phone, textInputAction: TextInputAction.next,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              WDropdown<String>(
                label: 'Gender', value: _gender,
                items: _genders.map((g) => DropdownMenuItem(value: g,
                    child: Text(g, style: WText.bodyR(color: WColors.heading)))).toList(),
                onChanged: (v) => setState(() => _gender = v),
              ),
              const SizedBox(height: 16),
              WInput(
                label: 'Date of Birth', hint: 'DD/MM/YYYY',
                controller: _dobCtrl, readOnly: true, onTap: _pickDate,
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
                label: 'Activity Level', value: _activity,
                items: _activities.map((a) => DropdownMenuItem(value: a,
                    child: Text(a, style: WText.small(color: WColors.heading), overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (v) => setState(() => _activity = v),
              ),
              const SizedBox(height: 32),
              WButton(label: 'Save Changes', loading: state.loading, onPressed: _save, showArrow: false),
              const SizedBox(height: 40),
            ]),
          ),
        ),
      ),
    );
  }
}
