import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../constants/app_colors/app_colors.dart';

/// Simple full-screen overlay loader + tiny inline loader.
class AppLoader {
  AppLoader._();

  /// Shows a non-blocking overlay with just a spinner.
  static void showOverlay(
      BuildContext context, {
        bool dismissible = false,
      }) {
    // Do NOT await this; we want it non-blocking.
    showGeneralDialog(
      context: context,
      barrierDismissible: dismissible,
      barrierColor: AppColors.overlay,
      barrierLabel: 'Loading',
      transitionBuilder: (ctx, a, __, child) =>
          FadeTransition(opacity: a, child: child),
      pageBuilder: (ctx, _, __) {
        return Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  border: Border.all(color: AppColors.gray200),
                  boxShadow: AppColors.elevationLg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Closes the overlay if it is open.
  static void hideOverlay(BuildContext context) {
    Navigator.of(context, rootNavigator: true).maybePop();
  }

  /// Helper to run any async [task] while showing the overlay.
  static Future<T> runWithOverlay<T>(
      BuildContext context, {
        required Future<T> Function() task,
        bool dismissible = false,
      }) async {
    showOverlay(context, dismissible: dismissible);
    try {
      return await task();
    } finally {
      hideOverlay(context);
    }
  }
}

/// Compact loader for inline usage (e.g., inside buttons, cards).
class InlineLoader extends StatelessWidget {
  const InlineLoader({super.key, this.size = 20, this.strokeWidth = 2.4});
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(strokeWidth: strokeWidth),
    );
  }
}
