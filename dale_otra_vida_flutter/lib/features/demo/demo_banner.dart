import 'package:dale_otra_vida_flutter/core/theme/app_colors.dart';
import 'package:dale_otra_vida_flutter/core/theme/app_spacing.dart';
import 'package:dale_otra_vida_flutter/core/theme/app_typography.dart';
import 'package:dale_otra_vida_flutter/features/demo/demo_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Slim, persistent strip shown above the whole app while the demo account is
/// signed in. "Crear cuenta" ends the demo session and opens the registration.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key, required this.onCreateAccount});

  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.textPrimary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.m,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  'Estás en la demo',
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(color: Colors.white),
                ),
              ),
              Text(
                '  ·  ',
                style: AppTypography.caption.copyWith(color: Colors.white),
              ),
              TextButton(
                onPressed: onCreateAccount,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(48, 40),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
                  tapTargetSize: MaterialTapTargetSize.padded,
                  textStyle: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
                child: const Text('Crear cuenta'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Puts the [DemoBanner] above [child] while [demoMode] is on.
class DemoBannerHost extends StatelessWidget {
  const DemoBannerHost({
    super.key,
    required this.child,
    this.onCreateAccount,
    this.listenable,
  });

  final Widget? child;

  /// Defaults to leaving the demo for the registration.
  final VoidCallback? onCreateAccount;

  /// Defaults to [demoMode].
  final ValueListenable<bool>? listenable;

  @override
  Widget build(BuildContext context) {
    final content = child ?? const SizedBox.shrink();
    return ValueListenableBuilder<bool>(
      valueListenable: listenable ?? demoMode,
      child: content,
      builder: (context, inDemo, content) {
        if (!inDemo) return content!;
        return Column(
          children: [
            DemoBanner(
              onCreateAccount:
                  onCreateAccount ?? () => leaveDemo(toRegistration: true),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: content!,
              ),
            ),
          ],
        );
      },
    );
  }
}
