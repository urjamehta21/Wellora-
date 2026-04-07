import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final user  = state.user;
    final name  = user?.name ?? '—';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              Expanded(child: Text('My Profile', style: WText.h4(), textAlign: TextAlign.center)),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/settings'),
                child: Container(width: 40, height: 40,
                    decoration: BoxDecoration(color: WColors.n200, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.settings_outlined, size: 20, color: WColors.heading)),
              ),
            ]),
          ),
          const SizedBox(height: 24),

          // Avatar
          Stack(alignment: Alignment.bottomRight, children: [
            CircleAvatar(
              radius: 56,
              backgroundColor: WColors.primaryLight,
              backgroundImage: user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null,
              child: user?.photoUrl == null
                  ? Text(initial, style: WText.h1(color: WColors.primary).copyWith(fontSize: 40))
                  : null,
            ),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/edit-profile'),
              child: Container(width: 32, height: 32,
                  decoration: BoxDecoration(color: WColors.primary, shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2)),
                  child: const Icon(Icons.edit_rounded, color: Colors.white, size: 16)),
            ),
          ]),
          const SizedBox(height: 12),

          Text(name, style: WText.h3()),
          Text(user?.email ?? '', style: WText.small()),
          const SizedBox(height: 8),
          if (user?.fitnessGoal != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(color: WColors.primaryLight, borderRadius: BorderRadius.circular(80)),
              child: Text(user!.fitnessGoal!, style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 24),

          // Stats bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: WColors.primaryLight, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                _Stat(label: 'Height', value: user?.height != null ? '${user!.height!.round()} cm' : '—'),
                Container(width: 1, height: 40, color: WColors.n300),
                _Stat(label: 'Weight', value: user?.weight != null ? '${user!.weight!.round()} kg' : '—'),
                Container(width: 1, height: 40, color: WColors.n300),
                _Stat(label: 'BMI', value: user?.bmi ?? '—'),
                Container(width: 1, height: 40, color: WColors.n300),
                _Stat(label: 'Cal Goal', value: '${user?.targetCalories ?? 1500}'),
              ]),
            ),
          ),
          const SizedBox(height: 24),

          // Info rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              _InfoRow(icon: Icons.person_outline, label: 'Full Name', value: user?.name ?? '—'),
              _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user?.email ?? '—'),
              _InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: user?.phone.isEmpty == true ? '—' : (user?.phone ?? '—')),
              _InfoRow(icon: Icons.wc_outlined, label: 'Gender', value: user?.gender ?? '—'),
              _InfoRow(icon: Icons.cake_outlined, label: 'Date of Birth', value: user?.dateOfBirth ?? '—'),
              _InfoRow(icon: Icons.directions_run_outlined, label: 'Activity Level',
                  value: user?.activityLevel ?? '—', multiline: true),
              _InfoRow(icon: Icons.restaurant_outlined, label: 'Diet', value: user?.dietPreference ?? '—'),
              _InfoRow(icon: Icons.bolt_outlined, label: 'Intensity', value: user?.intensity ?? '—'),
            ]),
          ),
          const SizedBox(height: 20),

          // Edit button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: SizedBox(
              width: double.infinity, height: 56,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/edit-profile'),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('Edit Profile'),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Expanded(child: Column(children: [
    Text(value, style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w700),
        overflow: TextOverflow.ellipsis),
    Text(label, style: WText.label()),
  ]));
}

class _InfoRow extends StatelessWidget {
  final IconData icon; final String label, value; final bool multiline;
  const _InfoRow({required this.icon, required this.label, required this.value, this.multiline = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: WColors.n200))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 20, color: WColors.n500),
      const SizedBox(width: 16),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: WText.small(color: WColors.n500)),
        Text(value, style: WText.bodyM(),
            maxLines: multiline ? 3 : 1, overflow: TextOverflow.ellipsis),
      ])),
    ]),
  );
}
