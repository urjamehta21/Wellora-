import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

// ═══════════════════════════════════════════════════════════════════════════
// GOAL SETUP
// ═══════════════════════════════════════════════════════════════════════════
class GoalSetupScreen extends StatefulWidget {
  const GoalSetupScreen({super.key});
  @override
  State<GoalSetupScreen> createState() => _GoalSetupScreenState();
}

class _GoalSetupScreenState extends State<GoalSetupScreen> {
  String? _goal;
  String? _diet;
  String? _intensity;

  static const _goals = [
    _GoalOpt(Icons.trending_down_rounded,   'Lose Weight',  'Burn fat and slim down'),
    _GoalOpt(Icons.fitness_center_rounded,  'Build Muscle', 'Gain strength and mass'),
    _GoalOpt(Icons.favorite_rounded,        'Stay Healthy', 'Maintain general wellness'),
    _GoalOpt(Icons.bolt_rounded,            'Boost Energy', 'Increase stamina & energy'),
  ];
  static const _diets       = ['No preference','Vegetarian','Vegan','Keto','Paleo'];
  static const _intensities = ['Light','Moderate','Intense','Extreme'];

  Future<void> _save() async {
    if (_goal == null) {
      showSnack(context, 'Please select a fitness goal', isError: true); return;
    }
    final state = context.read<AppState>();
    final updated = state.user!.copyWith(
      fitnessGoal: _goal,
      dietPreference: _diet,
      intensity: _intensity,
      goalSetup: true,
    );
    final ok = await state.saveProfile(updated);
    if (!mounted) return;
    if (ok) Navigator.pushReplacementNamed(context, '/diet-setup');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 24),
            const WBackButton(),
            const SizedBox(height: 24),
            Text("What's your\nFitness Goal?", style: WText.h1()),
            const SizedBox(height: 8),
            Text("We'll personalise your plan based on your primary objective", style: WText.bodyR()),
            const SizedBox(height: 32),

            // Goal options
            ..._goals.map((opt) {
              final sel = _goal == opt.label;
              return GestureDetector(
                onTap: () => setState(() => _goal = opt.label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: sel ? WColors.primaryLight : WColors.n200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? WColors.primary : WColors.n300, width: sel ? 1.5 : 1),
                  ),
                  child: Row(children: [
                    Icon(opt.icon, color: sel ? WColors.primary : WColors.n500, size: 22),
                    const SizedBox(width: 16),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(opt.label, style: WText.bodyM(color: sel ? WColors.primary : WColors.heading)),
                      Text(opt.sublabel, style: WText.small()),
                    ])),
                    Icon(sel ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                        color: sel ? WColors.primary : WColors.n400),
                  ]),
                ),
              );
            }),
            const SizedBox(height: 24),

            Text('Diet Preference', style: WText.bodyM()),
            const SizedBox(height: 12),
            WChipGroup(options: _diets, selected: _diet, onSelect: (v) => setState(() => _diet = v)),
            const SizedBox(height: 24),

            Text('Training Intensity', style: WText.bodyM()),
            const SizedBox(height: 12),
            WChipGroup(options: _intensities, selected: _intensity, onSelect: (v) => setState(() => _intensity = v)),
            const SizedBox(height: 40),

            WButton(label: 'Continue', loading: state.loading, onPressed: _save),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}

class _GoalOpt {
  final IconData icon; final String label; final String sublabel;
  const _GoalOpt(this.icon, this.label, this.sublabel);
}

// ═══════════════════════════════════════════════════════════════════════════
// DIET SETUP (Calorie & macro targets)
// ═══════════════════════════════════════════════════════════════════════════
class DietSetupScreen extends StatefulWidget {
  const DietSetupScreen({super.key});
  @override
  State<DietSetupScreen> createState() => _DietSetupScreenState();
}

class _DietSetupScreenState extends State<DietSetupScreen> {
  int    _targetCals  = 1500;
  double _proteinPct  = 30;
  double _carbsPct    = 40;
  double _fatPct      = 30;

  // Default workout plan seeded after diet setup
  static List<WorkoutDay> get _defaultPlan => [
    WorkoutDay(dayNumber:1, title:'Day 1', workoutType:'Plyometrics',    description:'High-intensity jump training',       durationMin:35),
    WorkoutDay(dayNumber:2, title:'Day 2', workoutType:'Strength Interval', description:'Full-body strength circuits',      durationMin:40),
    WorkoutDay(dayNumber:3, title:'Day 3', workoutType:'Plyometrics',    description:'Power and agility drills',           durationMin:35),
    WorkoutDay(dayNumber:4, title:'Day 4', workoutType:'HIIT',           description:'High-intensity interval training',   durationMin:30),
    WorkoutDay(dayNumber:5, title:'Day 5', workoutType:'Cardio',         description:'Steady-state cardio session',        durationMin:45),
    WorkoutDay(dayNumber:6, title:'Day 6', workoutType:'Yoga & Stretch', description:'Recovery, flexibility & mindfulness',durationMin:40),
    WorkoutDay(dayNumber:7, title:'Day 7', workoutType:'Rest Day',       description:'Full rest and recovery',             durationMin:0),
  ];

  Future<void> _save() async {
    final state = context.read<AppState>();
    final updated = state.user!.copyWith(targetCalories: _targetCals);
    final ok = await state.saveProfile(updated);
    if (!mounted) return;
    if (ok) {
      // Seed default workout plan
      await state.seedWorkouts(_defaultPlan);
      Navigator.pushReplacementNamed(context, '/main');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final proteinCal = (_targetCals * _proteinPct / 100 / 4).round();
    final carbsCal   = (_targetCals * _carbsPct  / 100 / 4).round();
    final fatCal     = (_targetCals * _fatPct    / 100 / 9).round();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 24),
            const WBackButton(),
            const SizedBox(height: 24),
            Text('Set your\nDiet & Calorie Goals', style: WText.h1()),
            const SizedBox(height: 8),
            Text('Adjust your daily calorie target and macronutrient split', style: WText.bodyR()),
            const SizedBox(height: 48),

            // Calorie display
            Center(child: Column(children: [
              Text('Daily Calorie Target', style: WText.small(color: WColors.n500)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$_targetCals', style: WText.h1(color: WColors.primary).copyWith(fontSize: 52)),
                const SizedBox(width: 8),
                Text('kcal', style: WText.bodyR(color: WColors.n500)),
              ]),
            ])),
            const SizedBox(height: 4),
            Slider(
              value: _targetCals.toDouble(), min: 1000, max: 4000, divisions: 60,
              label: '$_targetCals kcal',
              onChanged: (v) => setState(() => _targetCals = v.round()),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('1000 kcal', style: WText.small(color: WColors.n500)),
              Text('4000 kcal', style: WText.small(color: WColors.n500)),
            ]),
            const SizedBox(height: 40),

            // Macros card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: WColors.n200, borderRadius: BorderRadius.circular(16)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Macronutrient Split', style: WText.bodyM()),
                const SizedBox(height: 20),
                _MacroRow(label: 'Protein', pct: _proteinPct, grams: proteinCal, color: WColors.primary,
                    onChanged: (v) => setState(() => _proteinPct = v)),
                const SizedBox(height: 16),
                _MacroRow(label: 'Carbs', pct: _carbsPct, grams: carbsCal, color: const Color(0xFFF59E0B),
                    onChanged: (v) => setState(() => _carbsPct = v)),
                const SizedBox(height: 16),
                _MacroRow(label: 'Fat', pct: _fatPct, grams: fatCal, color: const Color(0xFFEF4444),
                    onChanged: (v) => setState(() => _fatPct = v)),
              ]),
            ),
            const SizedBox(height: 48),
            WButton(label: "Let's start!", loading: state.loading, onPressed: _save, showArrow: false),
            const SizedBox(height: 40),
          ]),
        ),
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  final String label; final double pct; final int grams;
  final Color color; final ValueChanged<double> onChanged;
  const _MacroRow({required this.label, required this.pct, required this.grams,
      required this.color, required this.onChanged});

  @override
  Widget build(BuildContext context) => Column(children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: WText.small()),
      Text('${pct.round()}%  (~${grams}g)',
          style: WText.small(color: color).copyWith(fontWeight: FontWeight.w600)),
    ]),
    const SizedBox(height: 6),
    SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: color, thumbColor: color,
        overlayColor: color.withOpacity(0.12), inactiveTrackColor: WColors.n300,
      ),
      child: Slider(value: pct, min: 10, max: 60, divisions: 50, onChanged: onChanged),
    ),
  ]);
}
