import 'package:flutter/material.dart';

import '../../../constants/app_colors/app_colors.dart';
enum AppButtonVariant { primary, secondary, outline, subtle, danger, link }
enum AppButtonSize { xs, sm, md, lg }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.leading,
    this.trailing,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.loading = false,
    this.fullWidth = false,
    this.enabled = true,
    this.tooltip,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool fullWidth;
  final bool enabled;
  final String? tooltip;

  EdgeInsets get _padding {
    switch (size) {
      case AppButtonSize.xs: return const EdgeInsets.symmetric(horizontal: 10, vertical: 8);
      case AppButtonSize.sm: return const EdgeInsets.symmetric(horizontal: 12, vertical: 10);
      case AppButtonSize.md: return const EdgeInsets.symmetric(horizontal: 16, vertical: 14);
      case AppButtonSize.lg: return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    }
  }

  double get _radius {
    switch (size) {
      case AppButtonSize.xs: return 10;
      case AppButtonSize.sm: return 12;
      case AppButtonSize.md: return 14;
      case AppButtonSize.lg: return 16;
    }
  }

  TextStyle _textStyle(ColorScheme cs) {
    final base = ThemeData.light().textTheme.labelLarge!;
    return base.copyWith(
      color: _foregroundColor(cs),
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
    );
  }

  Color _foregroundColor(ColorScheme cs) {
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.secondary:
      case AppButtonVariant.danger:
        return Colors.white;
      case AppButtonVariant.link:
        return cs.primary;
      case AppButtonVariant.outline:
      case AppButtonVariant.subtle:
        return AppColors.gray700;
    }
  }

  Color _background(ColorScheme cs) {
    switch (variant) {
      case AppButtonVariant.primary:
        return enabled ? cs.primary : AppColors.gray300;
      case AppButtonVariant.secondary:
        return enabled ? cs.secondary : AppColors.gray300;
      case AppButtonVariant.danger:
        return enabled ? cs.error : AppColors.gray300;
      case AppButtonVariant.outline:
      case AppButtonVariant.subtle:
      case AppButtonVariant.link:
        return Colors.white;
    }
  }

  BorderSide _border(ColorScheme cs) {
    switch (variant) {
      case AppButtonVariant.outline:
        return BorderSide(color: enabled ? cs.primary : AppColors.gray300, width: 1.4);
      case AppButtonVariant.subtle:
        return const BorderSide(color: AppColors.outline);
      case AppButtonVariant.link:
        return BorderSide.none;
      default:
        return BorderSide.none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null && !loading) ...[
          leading!, const SizedBox(width: 8),
        ],
        Flexible(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: loading
                ? SizedBox(
              key: const ValueKey('loader'),
              width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: _foregroundColor(cs)),
            )
                : Text(key: const ValueKey('label'), label, overflow: TextOverflow.ellipsis),
          ),
        ),
        if (trailing != null && !loading) ...[
          const SizedBox(width: 8), trailing!,
        ],
      ],
    );

    final btn = ConstrainedBox(
      constraints: BoxConstraints(minWidth: fullWidth ? double.infinity : 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _background(cs),
          borderRadius: BorderRadius.circular(_radius),
          border: Border.fromBorderSide(_border(cs)),
          boxShadow: variant == AppButtonVariant.primary
              ? AppColors.elevationSm
              : const [],
        ),
        child: Padding(
          padding: _padding,
          child: DefaultTextStyle(style: _textStyle(cs), child: child),
        ),
      ),
    );

    final clickable = enabled && !loading ? (onPressed ?? () {}) : null;

    final wrapped = MouseRegion(
      cursor: clickable != null ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: enabled ? 1 : 0.6,
        child: InkWell(
          borderRadius: BorderRadius.circular(_radius),
          onTap: clickable,
          hoverColor: variant == AppButtonVariant.link ? Colors.transparent : AppColors.gray50,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: btn,
        ),
      ),
    );

    return tooltip == null ? wrapped : Tooltip(message: tooltip!, child: wrapped);
  }
}
