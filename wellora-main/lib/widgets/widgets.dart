import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/theme.dart';

// ═══════════════════════════════════════════════════════════════════════════
// INPUT FIELD
// ═══════════════════════════════════════════════════════════════════════════
class WInput extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;

  const WInput({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.suffixIcon,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
    this.inputFormatters,
    this.onChanged,
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  @override
  State<WInput> createState() => _WInputState();
}

class _WInputState extends State<WInput> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label, style: WText.bodyM()),
      const SizedBox(height: 4),
      TextFormField(
        controller: widget.controller,
        obscureText: widget.isPassword && _obscure,
        keyboardType: widget.keyboardType,
        validator: widget.validator,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        maxLines: widget.isPassword ? 1 : widget.maxLines,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        focusNode: widget.focusNode,
        textInputAction: widget.textInputAction,
        onFieldSubmitted: widget.onFieldSubmitted,
        style: WText.bodyR(color: WColors.heading),
        decoration: InputDecoration(
          hintText: widget.hint,
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: WColors.n500, size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                )
              : widget.suffixIcon,
        ),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DROPDOWN FIELD
// ═══════════════════════════════════════════════════════════════════════════
class WDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?) onChanged;
  final String? Function(T?)? validator;

  const WDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
  });

  InputDecoration get _dec => InputDecoration(
    filled: true, fillColor: WColors.n100,
    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(80), borderSide: const BorderSide(color: WColors.n300)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(80), borderSide: const BorderSide(color: WColors.n300)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(80), borderSide: const BorderSide(color: WColors.primary, width: 1.5)),
  );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: WText.bodyM()),
      const SizedBox(height: 4),
      DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        decoration: _dec,
        hint: Text('Select', style: WText.bodyR(color: WColors.n400)),
        items: items,
        onChanged: onChanged,
        validator: validator,
        style: WText.bodyR(color: WColors.heading),
      ),
    ]);
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PRIMARY BUTTON
// ═══════════════════════════════════════════════════════════════════════════
class WButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool showArrow;
  final Color? color;
  final Color? textColor;
  final double height;

  const WButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
    this.showArrow = true,
    this.color,
    this.textColor,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? WColors.primary,
          foregroundColor: textColor ?? Colors.white,
        ),
        child: loading
            ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(label, style: WText.btn(color: textColor ?? Colors.white)),
                if (showArrow) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.white),
                ],
              ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// BACK BUTTON
// ═══════════════════════════════════════════════════════════════════════════
class WBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  const WBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).pop(),
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: WColors.n200, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: WColors.heading),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// BOTTOM NAV BAR
// ═══════════════════════════════════════════════════════════════════════════
class WNavBar extends StatelessWidget {
  final int index;
  final void Function(int) onTap;
  final int badgeCount;

  const WNavBar({super.key, required this.index, required this.onTap, this.badgeCount = 0});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: WColors.n100,
        border: Border(top: BorderSide(color: WColors.n200)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Color(0x10000000), blurRadius: 16, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 10, 28, 6),
          child: Row(children: [
            _NavItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today_rounded,
                label: 'My Plan', active: index == 0, onTap: () => onTap(0)),
            _NavItem(icon: Icons.local_fire_department_outlined, activeIcon: Icons.local_fire_department_rounded,
                label: 'Diet Goals', active: index == 1, onTap: () => onTap(1)),
            _NavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded,
                label: 'Notifications', active: index == 2, onTap: () => onTap(2), badge: badgeCount),
            _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded,
                label: 'My Profile', active: index == 3, onTap: () => onTap(3)),
          ]),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon, activeIcon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int badge;
  const _NavItem({required this.icon, required this.activeIcon, required this.label,
      required this.active, required this.onTap, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(children: [
            Icon(active ? activeIcon : icon, size: 24,
                color: active ? WColors.primary : WColors.n500),
            if (badge > 0)
              Positioned(right: 0, top: 0, child: Container(
                width: 14, height: 14,
                decoration: const BoxDecoration(color: WColors.error, shape: BoxShape.circle),
                child: Center(child: Text('$badge',
                    style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700))),
              )),
          ]),
          const SizedBox(height: 4),
          Text(label, style: WText.label(
              color: active ? WColors.primary : WColors.n500,
              weight: active ? FontWeight.w600 : FontWeight.w500)),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DIVIDER WITH TEXT
// ═══════════════════════════════════════════════════════════════════════════
class WDivider extends StatelessWidget {
  final String text;
  const WDivider({super.key, this.text = 'or'});

  @override
  Widget build(BuildContext context) => Row(children: [
    const Expanded(child: Divider(color: WColors.n300)),
    Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(text, style: WText.small(color: WColors.n500))),
    const Expanded(child: Divider(color: WColors.n300)),
  ]);
}

// ═══════════════════════════════════════════════════════════════════════════
// SNACKBAR HELPER
// ═══════════════════════════════════════════════════════════════════════════
void showSnack(BuildContext ctx, String msg, {bool isError = false}) {
  ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
    content: Text(msg, style: WText.small(color: Colors.white)),
    backgroundColor: isError ? WColors.error : WColors.primary,
  ));
}

// ═══════════════════════════════════════════════════════════════════════════
// LOADING OVERLAY
// ═══════════════════════════════════════════════════════════════════════════
class WLoading extends StatelessWidget {
  const WLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: CircularProgressIndicator(color: WColors.primary),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// CHIP SELECTOR
// ═══════════════════════════════════════════════════════════════════════════
class WChipGroup extends StatelessWidget {
  final List<String> options;
  final String? selected;
  final void Function(String) onSelect;

  const WChipGroup({super.key, required this.options, required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8, runSpacing: 8,
    children: options.map((o) {
      final sel = selected == o;
      return GestureDetector(
        onTap: () => onSelect(o),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: sel ? WColors.primary : WColors.n100,
            borderRadius: BorderRadius.circular(80),
            border: Border.all(color: sel ? WColors.primary : WColors.n300),
          ),
          child: Text(o, style: WText.small(color: sel ? Colors.white : WColors.paragraph)),
        ),
      );
    }).toList(),
  );
}

// ═══════════════════════════════════════════════════════════════════════════
// SETTINGS TILE
// ═══════════════════════════════════════════════════════════════════════════
class WSettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? labelColor;
  final Widget? trailing;

  const WSettingsTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.labelColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: WColors.primary.withOpacity(0.10), shape: BoxShape.circle),
          child: Icon(icon, color: WColors.primary, size: 22),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(label, style: WText.h4(color: labelColor ?? WColors.paragraph))),
        trailing ?? const Icon(Icons.chevron_right, color: WColors.n500, size: 24),
      ]),
    ),
  );
}
