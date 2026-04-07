import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: const WBackButton(),
        leadingWidth: 72,
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 16),
            WSettingsTile(
              icon: Icons.edit_outlined,
              label: 'Edit Profile',
              onTap: () => Navigator.pushNamed(context, '/edit-profile'),
            ),
            WSettingsTile(
              icon: Icons.fitness_center_outlined,
              label: 'Exercise Packs',
              onTap: () => _showExercisePacks(context),
            ),
            WSettingsTile(
              icon: Icons.notifications_outlined,
              label: 'Reminders',
              onTap: () => _showReminders(context),
            ),
            WSettingsTile(
              icon: Icons.info_outline_rounded,
              label: 'About the App',
              onTap: () => _showAbout(context),
            ),
            WSettingsTile(
              icon: Icons.logout_rounded,
              label: 'Log out',
              labelColor: WColors.error,
              onTap: () => _confirmLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showExercisePacks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: WColors.n300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text('Exercise Packs', style: WText.h3()),
          const SizedBox(height: 16),
          ...[
            ('Beginner Bodyweight', '7 days · No equipment'),
            ('HIIT Blast',          '5 days · High intensity'),
            ('Yoga & Flexibility',  '6 days · Mat only'),
            ('Strength Builder',    '6 days · Gym required'),
          ].map((e) => _PackTile(title: e.$1, subtitle: e.$2)).toList(),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _showReminders(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      isScrollControlled: true,
      builder: (_) => const _RemindersSheet(),
    );
  }

  void _showAbout(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: WColors.n300, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 24),
          Container(width: 72, height: 72,
              decoration: const BoxDecoration(color: WColors.primaryLight, shape: BoxShape.circle),
              child: const Icon(Icons.favorite_rounded, color: WColors.primary, size: 36)),
          const SizedBox(height: 12),
          Text('Wellora', style: WText.h2()),
          Text('Version 1.0.0', style: WText.small()),
          const SizedBox(height: 16),
          Text(
            'Wellora is your all-in-one health & fitness companion. Track your workouts, log meals, and stay on top of your wellness goals — all in one place.',
            style: WText.bodyR(), textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _AboutLink(label: 'Privacy Policy'),
            Text(' · ', style: WText.small()),
            _AboutLink(label: 'Terms of Use'),
          ]),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 64, height: 64,
                decoration: BoxDecoration(color: WColors.error.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.logout_rounded, color: WColors.error, size: 32)),
            const SizedBox(height: 16),
            Text('Log out?', style: WText.h3()),
            const SizedBox(height: 8),
            Text('Are you sure you want to log out of your Wellora account?',
                style: WText.bodyR(), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await context.read<AppState>().signOut();
                  if (context.mounted) {
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: WColors.error),
                child: const Text('Log out'),
              )),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _PackTile extends StatefulWidget {
  final String title, subtitle;
  const _PackTile({required this.title, required this.subtitle});
  @override
  State<_PackTile> createState() => _PackTileState();
}

class _PackTileState extends State<_PackTile> {
  bool _selected = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _selected = !_selected),
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _selected ? WColors.primaryLight : WColors.n200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _selected ? WColors.primary : WColors.n300, width: _selected ? 1.5 : 1),
      ),
      child: Row(children: [
        Icon(Icons.fitness_center_rounded, color: _selected ? WColors.primary : WColors.n500, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: WText.bodyM(color: _selected ? WColors.primary : WColors.heading)),
          Text(widget.subtitle, style: WText.small()),
        ])),
        Icon(_selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: _selected ? WColors.primary : WColors.n400, size: 22),
      ]),
    ),
  );
}

class _RemindersSheet extends StatefulWidget {
  const _RemindersSheet();
  @override
  State<_RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends State<_RemindersSheet> {
  bool _workout = true, _meal = true, _weekly = false, _hydration = true;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Center(child: Container(width: 40, height: 4,
          decoration: BoxDecoration(color: WColors.n300, borderRadius: BorderRadius.circular(2)))),
      const SizedBox(height: 16),
      Text('Reminders', style: WText.h3()),
      const SizedBox(height: 8),
      Text('Control which push notifications you receive', style: WText.small()),
      const SizedBox(height: 20),
      _Toggle(label: 'Daily workout reminder', sub: 'Get reminded to complete your workout',
          val: _workout, onChanged: (v) => setState(() => _workout = v)),
      _Toggle(label: 'Meal log reminder', sub: 'Reminder to log your meals',
          val: _meal, onChanged: (v) => setState(() => _meal = v)),
      _Toggle(label: 'Hydration reminders', sub: 'Stay hydrated throughout the day',
          val: _hydration, onChanged: (v) => setState(() => _hydration = v)),
      _Toggle(label: 'Weekly progress report', sub: 'Summary of your weekly achievements',
          val: _weekly, onChanged: (v) => setState(() => _weekly = v)),
      const SizedBox(height: 24),
      WButton(label: 'Save Preferences', showArrow: false, onPressed: () {
        showSnack(context, 'Reminder preferences saved!');
        Navigator.pop(context);
      }),
      const SizedBox(height: 8),
    ]),
  );
}

class _Toggle extends StatelessWidget {
  final String label, sub;
  final bool val;
  final ValueChanged<bool> onChanged;
  const _Toggle({required this.label, required this.sub, required this.val, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: WText.bodyM()),
        Text(sub, style: WText.small()),
      ])),
      Switch(value: val, onChanged: onChanged, activeColor: WColors.primary),
    ]),
  );
}

class _AboutLink extends StatelessWidget {
  final String label;
  const _AboutLink({required this.label});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () {},
    child: Text(label, style: WText.small(color: WColors.primary).copyWith(
        decoration: TextDecoration.underline, fontWeight: FontWeight.w500)),
  );
}
