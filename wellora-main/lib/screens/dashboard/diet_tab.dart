import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/app_state.dart';
import '../../utils/theme.dart';
import '../../widgets/widgets.dart';

class DietTab extends StatelessWidget {
  const DietTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state  = context.watch<AppState>();
    final user   = state.user;
    final today  = state.todayNutrition;
    final target = user?.targetCalories ?? 1500;
    final consumed = today?.totalCalories ?? 0;
    final prot   = today?.totalProtein ?? 0;
    final carbs  = today?.totalCarbs   ?? 0;
    final fat    = today?.totalFat     ?? 0;
    final meals  = today?.meals ?? [];

    return SafeArea(
      bottom: false,
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: [
            Expanded(child: Text('Diet Goals', style: WText.h2())),
            GestureDetector(
              onTap: () => _showAddMeal(context),
              child: Container(width: 40, height: 40,
                  decoration: BoxDecoration(color: WColors.primary, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.add, color: Colors.white, size: 22)),
            ),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Calorie ring card
              _CalorieCard(consumed: consumed, target: target),
              const SizedBox(height: 16),

              // Macros
              Row(children: [
                _MacroCard(label: 'Protein', value: '${prot.round()}g', color: WColors.primary, icon: Icons.fitness_center_rounded),
                const SizedBox(width: 10),
                _MacroCard(label: 'Carbs', value: '${carbs.round()}g', color: const Color(0xFFF59E0B), icon: Icons.grain_rounded),
                const SizedBox(width: 10),
                _MacroCard(label: 'Fat', value: '${fat.round()}g', color: const Color(0xFFEF4444), icon: Icons.water_drop_outlined),
              ]),
              const SizedBox(height: 24),

              // Meals section
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("Today's Meals", style: WText.bodyM()),
                TextButton.icon(
                  onPressed: () => _showAddMeal(context),
                  icon: const Icon(Icons.add, size: 16, color: WColors.primary),
                  label: Text('Add', style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                ),
              ]),
              const SizedBox(height: 12),

              if (meals.isEmpty)
                _EmptyMeals(onAdd: () => _showAddMeal(context))
              else
                ...meals.asMap().entries.map((e) {
                  final m = e.value;
                  return Dismissible(
                    key: Key(m.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(color: WColors.error, borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.delete_outline, color: Colors.white),
                    ),
                    confirmDismiss: (_) async {
                      return await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: const Text('Delete meal?'),
                          content: Text('Remove "${m.name}" from your log?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(context, true),
                                child: Text('Delete', style: TextStyle(color: WColors.error))),
                          ],
                        ),
                      ) ?? false;
                    },
                    onDismissed: (_) => context.read<AppState>().deleteMeal(m.id),
                    child: _MealItem(meal: m),
                  );
                }),
            ]),
          ),
        ),
      ]),
    );
  }

  void _showAddMeal(BuildContext context) {
    final nameCtrl = TextEditingController();
    final calsCtrl = TextEditingController();
    final protCtrl = TextEditingController();
    final carbCtrl = TextEditingController();
    final fatCtrl  = TextEditingController();
    String mealType = 'lunch';
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(left: 24, right: 24, top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Handle bar
              Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: WColors.n300, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              Text('Log a Meal', style: WText.h3()),
              const SizedBox(height: 20),
              WInput(label: 'Meal name', hint: 'e.g. Chicken Rice', controller: nameCtrl,
                  textInputAction: TextInputAction.next,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Enter meal name' : null),
              const SizedBox(height: 14),
              WInput(label: 'Calories (kcal)', hint: '450', controller: calsCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  validator: (v) => v == null || v.isEmpty ? 'Enter calories' : null),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: WInput(label: 'Protein (g)', hint: '30', controller: protCtrl,
                    keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
                const SizedBox(width: 12),
                Expanded(child: WInput(label: 'Carbs (g)', hint: '45', controller: carbCtrl,
                    keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
                const SizedBox(width: 12),
                Expanded(child: WInput(label: 'Fat (g)', hint: '12', controller: fatCtrl,
                    keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly])),
              ]),
              const SizedBox(height: 16),
              Text('Meal Type', style: WText.bodyM()),
              const SizedBox(height: 8),
              WChipGroup(
                options: const ['Breakfast', 'Lunch', 'Dinner', 'Snack'],
                selected: _cap(mealType),
                onSelect: (v) => setS(() => mealType = v.toLowerCase()),
              ),
              const SizedBox(height: 24),
              WButton(
                label: 'Log Meal',
                showArrow: false,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final meal = MealEntry(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: nameCtrl.text.trim(),
                    calories: int.tryParse(calsCtrl.text) ?? 0,
                    proteinG: double.tryParse(protCtrl.text) ?? 0,
                    carbsG:   double.tryParse(carbCtrl.text) ?? 0,
                    fatG:     double.tryParse(fatCtrl.text)  ?? 0,
                    mealType: mealType,
                    loggedAt: DateTime.now(),
                  );
                  await ctx.read<AppState>().addMeal(meal);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ])),
          ),
        ),
      ),
    );
  }

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ─────────────────────────────────────────────────────────────────────────────
class _CalorieCard extends StatelessWidget {
  final int consumed, target;
  const _CalorieCard({required this.consumed, required this.target});

  @override
  Widget build(BuildContext context) {
    final pct = target > 0 ? (consumed / target).clamp(0.0, 1.0) : 0.0;
    final remaining = (target - consumed).clamp(0, target);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: WColors.primaryLight, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        SizedBox(width: 100, height: 100, child: Stack(alignment: Alignment.center, children: [
          CircularProgressIndicator(value: pct, strokeWidth: 10,
              backgroundColor: WColors.n300, color: WColors.primary, strokeCap: StrokeCap.round),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text('$consumed', style: WText.bodyM(color: WColors.primary).copyWith(fontSize: 20, fontWeight: FontWeight.w700)),
            Text('kcal', style: WText.small(color: WColors.n500)),
          ]),
        ])),
        const SizedBox(width: 20),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Daily Goal', style: WText.small(color: WColors.n500)),
          Text('$target kcal', style: WText.h3()),
          const SizedBox(height: 4),
          Text('$remaining kcal remaining',
              style: WText.small(color: remaining == 0 ? WColors.error : WColors.n500)),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: pct, minHeight: 5,
                  backgroundColor: WColors.n300,
                  color: pct >= 1.0 ? WColors.error : WColors.primary)),
        ])),
      ]),
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _MacroCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
    child: Column(children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(height: 6),
      Text(value, style: WText.bodyM(color: color), overflow: TextOverflow.ellipsis),
      Text(label, style: WText.small()),
    ]),
  ));
}

class _MealItem extends StatelessWidget {
  final MealEntry meal;
  const _MealItem({required this.meal});

  static const _mealIcons = {
    'breakfast': Icons.wb_sunny_outlined,
    'lunch': Icons.restaurant_outlined,
    'dinner': Icons.dinner_dining_outlined,
    'snack': Icons.cookie_outlined,
  };

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: WColors.n200, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WColors.n300)),
    child: Row(children: [
      Container(width: 40, height: 40,
          decoration: BoxDecoration(color: WColors.primaryLight, borderRadius: BorderRadius.circular(10)),
          child: Icon(_mealIcons[meal.mealType] ?? Icons.restaurant_outlined,
              color: WColors.primary, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(meal.name, style: WText.bodyM(), overflow: TextOverflow.ellipsis),
        Text(_cap(meal.mealType), style: WText.small()),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('${meal.calories} kcal',
            style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w600)),
        if (meal.proteinG > 0)
          Text('P:${meal.proteinG.round()}g C:${meal.carbsG.round()}g F:${meal.fatG.round()}g',
              style: WText.label(color: WColors.n500)),
      ]),
    ]),
  );

  String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _EmptyMeals extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyMeals({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(child: Column(children: [
    const SizedBox(height: 40),
    const Icon(Icons.restaurant_menu_outlined, size: 56, color: WColors.n400),
    const SizedBox(height: 12),
    Text('No meals logged yet', style: WText.bodyM(color: WColors.n500)),
    const SizedBox(height: 8),
    GestureDetector(onTap: onAdd,
        child: Text('Tap + to log your first meal',
            style: WText.small(color: WColors.primary).copyWith(fontWeight: FontWeight.w600))),
  ]));
}
