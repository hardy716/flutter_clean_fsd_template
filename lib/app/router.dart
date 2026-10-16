import 'package:go_router/go_router.dart';

import '../pages/order/order_page.dart';
import '../shared/routing/app_routes.dart';

/// Binds route names from [AppRoutes] to page widgets.
///
/// This is the only file in the app that knows both a route name and a page
/// widget. Features navigate by name via `context.pushNamed`, so no feature
/// ever imports `app/` or another feature's pages.
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.orderPath.replaceFirst(':orderId', 'demo'),
    routes: [
      GoRoute(
        name: AppRoutes.order,
        path: AppRoutes.orderPath,
        builder: (context, state) =>
            OrderPage(orderId: state.pathParameters['orderId']!),
      ),
    ],
  );
}
