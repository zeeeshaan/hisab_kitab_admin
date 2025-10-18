import 'package:flutter/material.dart';

import '../../../constants/app_colors/app_colors.dart';

enum ToastType { success, error, warning, info }

class AppToast {
  AppToast._();

  static IconData _icon(ToastType t) {
    switch (t) {
      case ToastType.success: return Icons.check_circle_rounded;
      case ToastType.error:   return Icons.error_rounded;
      case ToastType.warning: return Icons.warning_amber_rounded;
      case ToastType.info:    return Icons.info_rounded;
    }
  }

  static Color _color(ToastType t) {
    switch (t) {
      case ToastType.success: return AppColors.success;
      case ToastType.error:   return AppColors.danger;
      case ToastType.warning: return AppColors.warning;
      case ToastType.info:    return AppColors.info;
    }
  }

  /// Shows a centered dialog-styled toast. Auto-dismisses after [duration].
  ///
  /// If [action] is provided, a small button appears (e.g. "Retry").
  static Future<void> show(
      BuildContext context, {
        required String title,
        String? message,
        ToastType type = ToastType.info,
        Duration duration = const Duration(seconds: 2),
        String? actionLabel,
        VoidCallback? action,
        bool dismissible = true,
      }) async {
    final cs = Theme.of(context).colorScheme;

    final dialog = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Material(
          color: Colors.white,
          elevation: 0,
          borderRadius: BorderRadius.circular(16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: AppColors.elevationLg,
              border: Border.all(color: AppColors.gray200),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 56, width: 56,
                    decoration: BoxDecoration(
                      color: _color(type).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_icon(type), size: 28, color: _color(type)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.gray800),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: AppColors.gray600, height: 1.4),
                    ),
                  ],
                  if (action != null && actionLabel != null) ...[
                    const SizedBox(height: 12),
                    AppToastActionButton(label: actionLabel, onPressed: action, color: _color(type)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Show with fade+scale animation
    final route = _ToastRoute(
      barrierDismissible: dismissible,
      barrierLabel: 'Dismiss',
      barrierColor: AppColors.overlay,
      child: dialog,
      autoClose: duration,
    );

    await Navigator.of(context, rootNavigator: true).push(route);
  }
}

class AppToastActionButton extends StatelessWidget {
  const AppToastActionButton({super.key, required this.label, required this.onPressed, required this.color});
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () { Navigator.of(context, rootNavigator: true).maybePop(); onPressed(); },
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        foregroundColor: Colors.white,
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

// Custom PageRoute for animated toast dialog with auto-close
class _ToastRoute extends PageRoute<void> {
  _ToastRoute({
    required this.child,
    required this.autoClose,
    this.barrierDismissible = true,
    this.barrierLabel,
    this.barrierColor,
  });

  final Widget child;
  final Duration autoClose;
  @override
  final bool barrierDismissible;
  @override
  final String? barrierLabel;
  @override
  final Color? barrierColor;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 160);
  @override
  bool get opaque => false;
  @override
  bool get maintainState => true;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    Future.delayed(autoClose, () {
      if (isCurrent) Navigator.of(context, rootNavigator: true).maybePop();
    });
    final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.98, end: 1.0).animate(curve),
        child: child,
      ),
    );
  }
}
