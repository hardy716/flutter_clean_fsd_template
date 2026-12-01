import 'package:clean_fsd_counter/shared/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

/// `AppRoutes` is the indirection that lets features navigate without
/// importing `app/`. These assertions pin the contract the router binds to.
void main() {
  test('home is the root and the two paths do not collide', () {
    expect(AppRoutes.homePath, '/');
    expect(AppRoutes.counterPath, '/counter');
    expect(AppRoutes.homePath, isNot(AppRoutes.counterPath));
  });

  test('route names are distinct and carry no path syntax', () {
    expect(AppRoutes.home, isNot(AppRoutes.counter));
    for (final name in [AppRoutes.home, AppRoutes.counter]) {
      expect(name, isNot(contains('/')));
      expect(name, isNot(contains(':')));
    }
  });
}
