/// Public API of the order feature.
///
/// Exposes the operation and its observable state, nothing else. There is no
/// notifier here to withhold — the write is a mutation over a repository call,
/// so the action provider *is* the public surface.
library;

export 'data/order_repository.dart' show OrderFailure;
export 'domain/entities/order_request.dart';
export 'presentation/notifiers/order_submission.dart'
    show
        submitOrderMutation,
        // The annotated function itself, not just its provider: `@Dependencies`
        // and `@Riverpod(dependencies: [...])` name functions, so a consumer
        // that declares this scoped provider needs the name in scope.
        submitOrderAction,
        submitOrderActionProvider;
