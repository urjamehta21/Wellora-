import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import 'main_shell.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state   = context.watch<AppState>();
    final user    = state.user;
    final days    = state.workouts;
    final nutrition = state.todayNutrition;
    final firstName = (user?.name ?? 'there').split(' ').first;
    final targetCals = user?.targetCalories ?? 1500;
    final consumed  = nutrition?.totalCalories ?? 0;

    // Current active day (first non-completed)
    final activeDay = days.indexWhere((d) => !d.completed);

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          // ── Sticky header ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(children: [
                Expanded(child: Text('Hello, $firstName 👋', style: WText.h2(), overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                _IconBtn(
                  icon: Icons.settings_outlined,
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                ),
              ]),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            sliver: SliverList(delegate: SliverChildListDelegate([
              // ── Calories card ───────────────────────────────────────
              _CaloriesCard(consumed: consumed, target: targetCals,
                  onTap: () => _switchToDiet(context)),
              const SizedBox(height: 24),

              // ── Stats row ────────────────────────────────────────────
              _StatsRow(user: user, daysCompleted: days.where((d) => d.completed).length),
              const SizedBox(height: 24),

              // ── Plan section ─────────────────────────────────────────
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Your Workout Plan', style: WText.bodyM()),
                if (days.isNotEmpty)
                  Text('${days.where((d) => d.completed).length}/${days.length} done',
                      style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w600)),
              ]),
              const SizedBox(height: 12),

              if (days.isEmpty)
                _EmptyPlan()
              else
                ...List.generate(days.length, (i) {
                  final day = days[i];
                  final isActive = i == activeDay;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _WorkoutCard(
                      day: day,
                      isActive: isActive,
                      onMarkDone: isActive ? () => _markDone(context, day) : null,
                    ),
                  );
                }),
            ])),
          ),
        ],
      ),
    );
  }

  void _switchToDiet(BuildContext ctx) {
    MainShell.of(ctx)?.switchTab(1);
  }

  Future<void> _markDone(BuildContext ctx, WorkoutDay day) async {
    final state = ctx.read<AppState>();
    await state.markWorkoutDone(day.dayNumber);
    if (ctx.mounted) {
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
        content: Text('${day.title} completed! 🎉', style: WText.small(color: Colors.white)),
        backgroundColor: WColors.primary,
      ));
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
class _CaloriesCard extends StatelessWidget {
  final int consumed, target;
  final VoidCallback onTap;
  const _CaloriesCard({required this.consumed, required this.target, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pct = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: WColors.primaryLight, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('$consumed / $target calories',
            style: WText.h2().copyWith(fontSize: 26), maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 4),
        Text('Track your fitness journey here', style: WText.small()),
        const SizedBox(height: 12),
        ClipRRect(borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
                value: pct, minHeight: 6,
                backgroundColor: WColors.n300, color: WColors.primary)),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: WColors.primary, borderRadius: BorderRadius.circular(80)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('Enter Data', style: WText.small(color: Colors.white).copyWith(fontWeight: FontWeight.w500)),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final UserModel? user;
  final int daysCompleted;
  const _StatsRow({required this.user, required this.daysCompleted});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _StatCard(label: 'BMI', value: user?.bmi ?? '—', icon: Icons.monitor_weight_outlined),
      const SizedBox(width: 12),
      _StatCard(label: 'Days Done', value: '$daysCompleted', icon: Icons.check_circle_outline_rounded),
      const SizedBox(width: 12),
      _StatCard(label: 'Goal', value: _short(user?.fitnessGoal ?? '—'), icon: Icons.flag_outlined),
    ]);
  }

  String _short(String s) => s.length > 10 ? '${s.substring(0,9)}…' : s;
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
    decoration: BoxDecoration(color: WColors.n200, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WColors.n300)),
    child: Column(children: [
      Icon(icon, color: WColors.primary, size: 20),
      const SizedBox(height: 6),
      Text(value, style: WText.bodyM(color: WColors.primary), overflow: TextOverflow.ellipsis),
      Text(label, style: WText.small()),
    ]),
  ));
}

class _WorkoutCard extends StatelessWidget {
  final WorkoutDay day;
  final bool isActive;
  final VoidCallback? onMarkDone;
  const _WorkoutCard({required this.day, required this.isActive, this.onMarkDone});

  static const _workoutImages = {
    'Plyometrics':       'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&q=80',
    'Strength Interval': 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=800&q=80',
    'HIIT':              'https://images.unsplash.com/photo-1549060279-7e168fcee0c2?w=800&q=80',
    'Cardio':            'https://images.unsplash.com/photo-1476480862126-209bfaa8edc8?w=800&q=80',
    'Yoga & Stretch':    'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=800&q=80',
    'Rest Day':          'https://images.unsplash.com/photo-1531917998974-eb2b81f3d82d?w=800&q=80',
  };

  @override
  Widget build(BuildContext context) {
    if (isActive) return _buildActiveCard(context);
    return _buildListCard();
  }

  Widget _buildListCard() {
    return Opacity(
      opacity: day.completed ? 0.7 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: day.completed ? WColors.cardBg : WColors.cardBg2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: WColors.n300),
        ),
        child: Row(children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: day.completed ? WColors.primaryMuted : WColors.n300, width: 2),
              color: day.completed ? WColors.primaryLight : Colors.transparent,
            ),
            child: day.completed ? const Icon(Icons.check_rounded, size: 14, color: WColors.primary) : null,
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(day.title,
                style: WText.bodyM().copyWith(
                    decoration: day.completed ? TextDecoration.lineThrough : null,
                    color: day.completed ? WColors.n500 : WColors.heading)),
            Text(day.workoutType, style: WText.small()),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: WColors.n300, borderRadius: BorderRadius.circular(80)),
            child: Text('${day.durationMin} min', style: WText.small()),
          ),
        ]),
      ),
    );
  }

  Widget _buildActiveCard(BuildContext context) {
    final imgUrl = _workoutImages[day.workoutType] ??
        'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=800&q=80';
    return Container(
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
      child: Stack(fit: StackFit.expand, children: [
        Image.network(imgUrl, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: WColors.primaryLight,
                child: const Icon(Icons.fitness_center, size: 60, color: WColors.primary))),
        Container(decoration: const BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Colors.transparent, Color(0xCC000000)], stops: [0.3, 1.0]))),
        Positioned(bottom: 16, left: 16, right: 16,
          child: Row(children: [
            Container(width: 20, height: 20,
                decoration: BoxDecoration(shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(day.title, style: WText.bodyM(color: Colors.white)),
              Text('${day.workoutType} · ${day.durationMin} min', style: WText.small(color: Colors.white70)),
            ])),
            if (onMarkDone != null)
              GestureDetector(
                onTap: onMarkDone,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(color: WColors.primary, borderRadius: BorderRadius.circular(80)),
                  child: Text('Mark Done', style: WText.small(color: Colors.white).copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}

class _EmptyPlan extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(child: Column(children: [
    const SizedBox(height: 32),
    const Icon(Icons.fitness_center_outlined, size: 56, color: WColors.n400),
    const SizedBox(height: 12),
    Text('No workout plan yet', style: WText.bodyM(color: WColors.n500)),
    Text('Complete your onboarding to get started', style: WText.small()),
  ]));
}

class _IconBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 40, height: 40,
        decoration: BoxDecoration(color: WColors.n200, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, size: 20, color: WColors.heading)),
  );
}
