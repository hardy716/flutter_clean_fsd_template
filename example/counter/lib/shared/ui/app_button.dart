import 'package:material_ui/material_ui.dart';

/// Which Material button renders an [AppButton].
enum AppButtonVariant { filled, outlined, text }

/// One button, three variants, one call site shape.
///
/// Pure presentation: it holds no provider and knows no feature, which is what
/// lets it live in `shared/` without the dependency rule objecting.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.variant = AppButtonVariant.filled,
    this.icon,
  });

  /// Convenience for the icon + label pairing every call site here uses.
  factory AppButton.icon({
    Key? key,
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    AppButtonVariant variant = AppButtonVariant.filled,
  }) {
    return AppButton(
      key: key,
      onPressed: onPressed,
      variant: variant,
      icon: icon,
      child: Text(label),
    );
  }

  final VoidCallback? onPressed;
  final Widget child;
  final AppButtonVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Widget buttonChild = icon == null
        ? child
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [Icon(icon), const SizedBox(width: 8), child],
          );

    return switch (variant) {
      AppButtonVariant.filled => ElevatedButton(
        onPressed: onPressed,
        child: buttonChild,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: onPressed,
        child: buttonChild,
      ),
      AppButtonVariant.text => TextButton(
        onPressed: onPressed,
        child: buttonChild,
      ),
    };
  }
}
