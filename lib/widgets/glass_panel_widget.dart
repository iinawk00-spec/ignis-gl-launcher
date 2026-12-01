import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class GlassPanelWidget extends StatelessWidget {
  final AppThemeTokens tokens;
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool border;
  final Color? fillColor;
  final Clip clipBehavior;

  const GlassPanelWidget({
    super.key,
    required this.tokens,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding,
    this.margin,
    this.border = true,
    this.fillColor,
    this.clipBehavior = Clip.antiAlias,
  });

  @override
  Widget build(BuildContext context) {
    final panel = Container(
      padding: padding,
      margin: margin,
      decoration: BoxDecoration(
        color: fillColor ?? tokens.glassFill,
        borderRadius: borderRadius,
        border: border ? Border.all(color: tokens.glassBorder, width: 1) : null,
      ),
      child: child,
    );
    if (tokens.blurSigma <= 0) return panel;
    return ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: clipBehavior,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: tokens.blurSigma, sigmaY: tokens.blurSigma),
        child: panel,
      ),
    );
  }
}
