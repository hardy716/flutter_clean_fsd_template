import 'package:flutter_clean_fsd_template/shared/session/session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  test('session survives losing all its listeners', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final sub = container.listen(sessionProvider, (_, _) {});
    final first = container.read(sessionProvider);
    sub.close();

    // keepAlive: true means the same instance is still there after the last
    // listener goes away. An autoDispose provider would rebuild here.
    expect(container.read(sessionProvider), same(first));
  });
}
