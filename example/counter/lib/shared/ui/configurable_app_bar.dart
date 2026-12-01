import 'package:material_ui/material_ui.dart';

/// One trailing icon button in a [ConfigurableAppBar].
class AppBarAction {
  const AppBarAction({
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
}

/// Everything a page wants to say about its app bar, as data.
class AppBarConfig {
  const AppBarConfig({
    required this.title,
    this.backgroundColor,
    this.showLeading = true,
    this.actions = const [],
  });

  final String title;
  final Color? backgroundColor;
  final bool showLeading;
  final List<AppBarAction> actions;
}

/// The app bar every page uses, driven by an [AppBarConfig].
///
/// In canonical FSD this was a `widgets/` layer slice — cross-feature UI that
/// is more than a primitive. Clean FSD has no `widgets/` layer, and it does
/// not need one here: this widget depends on no feature, so `shared/ui/` is
/// exactly where the dependency rule wants it.
class ConfigurableAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const ConfigurableAppBar({
    super.key,
    required this.config,
    this.onLeadingPressed,
  });

  final AppBarConfig config;
  final VoidCallback? onLeadingPressed;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(config.title),
      backgroundColor:
          config.backgroundColor ??
          Theme.of(context).colorScheme.inversePrimary,
      leading: config.showLeading
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onLeadingPressed,
            )
          : null,
      actions: [
        for (final action in config.actions)
          IconButton(
            icon: Icon(action.icon),
            onPressed: action.onPressed,
            tooltip: action.tooltip,
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
