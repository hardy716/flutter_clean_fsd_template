/// The counter slice's public surface.
///
/// Everything another layer is allowed to touch is exported here and nothing
/// else. `features/counter_session/` and `pages/counter/` reach the counter
/// only through this file — the architecture test fails the build if anything
/// imports a path below it.
library;

export 'data/counter_repository.dart' show counterRepositoryProvider;
export 'domain/entities/counter.dart';
export 'domain/entities/counter_state.dart';
export 'presentation/notifiers/counter_notifier.dart'
    show counterNotifierProvider;
export 'presentation/widgets/counter_display.dart';
export 'presentation/widgets/decrement_button.dart';
export 'presentation/widgets/increment_button.dart';
export 'presentation/widgets/reset_button.dart';
