import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;

  const GradientBackground({
    super.key,
    required this.child,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors ?? AppTheme.backgroundGradient.colors,
          begin: AppTheme.backgroundGradient.begin,
          end: AppTheme.backgroundGradient.end,
        ),
      ),
      child: child,
    );
  }
}
