import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const seed = Color(0xFF4F46E5);
  static const income = Color(0xFF16A34A);
  static const expense = Color(0xFFE11D48);
  static const gradientStart = Color(0xFF4F46E5);
  static const gradientEnd = Color(0xFF7C3AED);
}

class AppTheme {
  AppTheme._();

  static ThemeData light = _build(Brightness.light);
  static ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: b);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          b == Brightness.light ? const Color(0xFFF5F6FA) : scheme.surface,
    );
  }
}

/// Flat app bar that blends into the page background.
AppBar flatAppBar(BuildContext context, String title, {List<Widget>? actions, Widget? leading}) {
  return AppBar(
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    leading: leading,
    actions: actions,
  );
}

/// Rounded "card" decoration used by sections across the app.
BoxDecoration panelDecoration(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  final isLight = Theme.of(context).brightness == Brightness.light;
  return BoxDecoration(
    color: isLight ? Colors.white : scheme.surfaceContainerHigh,
    borderRadius: BorderRadius.circular(20),
    boxShadow: isLight
        ? [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 16, offset: const Offset(0, 6))]
        : null,
  );
}

InputDecoration fieldDecoration(BuildContext context, String label, IconData icon) {
  final scheme = Theme.of(context).colorScheme;
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Theme.of(context).brightness == Brightness.light
        ? Colors.white
        : scheme.surfaceContainerHigh,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: scheme.outlineVariant),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: scheme.primary, width: 2),
    ),
  );
}
