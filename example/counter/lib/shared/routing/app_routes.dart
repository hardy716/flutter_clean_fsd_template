/// Route names and path templates. **Strings only.**
///
/// This file must never import a widget, a page, or a feature. It is the
/// indirection that lets `features/` navigate without depending on `app/`
/// or on each other. `lib/app/router.dart` is the only place that maps these
/// names to widgets.
abstract final class AppRoutes {
  static const String home = 'home';
  static const String homePath = '/';

  static const String counter = 'counter';
  static const String counterPath = '/counter';
}
