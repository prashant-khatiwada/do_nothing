import 'package:flutter/material.dart';
import 'package:do_nothing/theme/app_theme.dart';

class FlatCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? borderRadius;
  final VoidCallback? onTap;

  const FlatCard({
    super.key,
    required this.child,
    this.color,
    this.padding,
    this.margin,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadiusVal = borderRadius ?? 16;
    final card = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(20),
      child: child,
    );

    return Material(
      color: color ?? AppTheme.surface,
      borderRadius: BorderRadius.circular(borderRadiusVal),
      clipBehavior: Clip.antiAlias,
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(borderRadiusVal),
              child: card,
            )
          : card,
    );
  }
}

