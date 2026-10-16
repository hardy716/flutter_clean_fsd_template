import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session.g.dart';

/// The signed-in identity.
class Session {
  const Session({required this.userId});
  final String userId;
}

/// KEEPALIVE JUSTIFICATION: identity must survive every navigation. Letting
/// this auto-dispose would re-authenticate on each route change.
///
/// Note that `keepAlive` is NOT Riverpod's default: hand-written providers
/// default to `isAutoDispose = false`
/// (riverpod-3.2.1/lib/src/providers/provider.dart:24), while `@riverpod`
/// codegen emits `isAutoDispose: !keepAlive` with `keepAlive = false`
/// (riverpod_annotation-4.0.2/lib/src/riverpod_annotation.dart:24,
/// riverpod_generator-4.0.3/lib/src/templates/provider.dart:113). So under
/// this standard everything auto-disposes unless annotated like this.
@Riverpod(keepAlive: true)
Session session(Ref ref) => const Session(userId: 'demo-user');
