import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Logs provider failures in debug builds.
///
/// `ProviderObserver` is `base` as of riverpod 3.0 — it must be extended,
/// not implemented. A `base` supertype requires every subtype to declare
/// `base`, `final`, or `sealed` too, so this class propagates `base`.
base class LoggingObserver extends ProviderObserver {
  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[provider failed] ${context.provider.name ?? context.provider.runtimeType}: $error',
      );
    }
  }
}
