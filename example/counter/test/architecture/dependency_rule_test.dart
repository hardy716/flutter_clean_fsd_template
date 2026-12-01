// Copied from the template root's test/architecture/dependency_rule_test.dart.
//
// Three things had to change, and each one is a way the copy could have been
// silently vacuous instead of wrong:
//
//   1. `_package` is hardcoded. Left as the template's name, every
//      `package:clean_fsd_counter/...` import would be read as an external
//      dependency and skipped, so no rule would apply to anything.
//   2. `_dartFilesUnder` skipped only `*.g.dart`. This app also generates
//      `*.freezed.dart`, which is generated code nobody can hand-fix, so it is
//      excluded on the same grounds.
//   3. Rule 6 names the transport file by path literal. The template's is
//      `shared/network/api_client.dart`; this app's is `dio_client.dart`.
//      Unchanged, that assertion would have passed while testing nothing —
//      exactly the vacuity the "lib/ is non-empty" guard exists to catch.

@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _package = 'clean_fsd_counter';

/// Every import/export target in [file], as a path relative to `lib/`.
/// Returns null entries for targets outside this package (pub deps), which
/// callers skip.
Iterable<String?> _localTargets(File file) {
  final libDir = p.join(Directory.current.path, 'lib');
  final fileDir = p.dirname(file.path);
  final pattern = RegExp(
    r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""",
    multiLine: true,
  );

  return pattern.allMatches(file.readAsStringSync()).map((m) {
    final uri = m.group(1)!;
    if (uri.startsWith('package:$_package/')) {
      return uri.substring('package:$_package/'.length);
    }
    if (uri.startsWith('package:') || uri.startsWith('dart:')) return null;
    // Relative import: resolve against the importing file, then relativize
    // to lib/. Escapes out of lib/ come back with a leading '..'.
    return p.relative(p.normalize(p.join(fileDir, uri)), from: libDir);
  });
}

List<File> _dartFilesUnder(String dir) {
  final root = Directory(dir);
  if (!root.existsSync()) return const [];
  return root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.endsWith('.g.dart'))
      .where((f) => !f.path.endsWith('.freezed.dart'))
      .toList();
}

/// 'features/shipping/data/x.dart' -> 'shipping'; null when not in a feature.
String? _featureOf(String libRelative) {
  final parts = p.split(libRelative);
  if (parts.length < 2 || parts.first != 'features') return null;
  return parts[1];
}

void main() {
  final libFiles = _dartFilesUnder('lib');
  final libDir = p.join(Directory.current.path, 'lib');

  test('lib/ is non-empty (guards against a silently vacuous suite)', () {
    expect(libFiles, isNotEmpty);
  });

  test('the feature dependency graph is acyclic', () {
    // A feature may import another feature's barrel — one unidirectional
    // edge is legal. Only a cycle in the feature graph is not. Internals
    // edges are included here too (they are already illegal under the next
    // test) so the cycle check stays robust even if that rule is ever
    // loosened.
    final edges = <String, Set<String>>{};

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      final owner = _featureOf(self);
      if (owner == null) continue;

      for (final target in _localTargets(file)) {
        if (target == null) continue;
        final targetFeature = _featureOf(target);
        if (targetFeature == null) continue;
        if (targetFeature == owner) continue;
        edges.putIfAbsent(owner, () => <String>{}).add(targetFeature);
      }
    }

    final cycles = <String>{};
    final visiting = <String>{};
    final visited = <String>{};
    final path = <String>[];

    void dfs(String node) {
      if (visited.contains(node)) return;
      visiting.add(node);
      path.add(node);

      final targets = (edges[node] ?? const <String>{}).toList()..sort();
      for (final next in targets) {
        if (visiting.contains(next)) {
          final start = path.indexOf(next);
          cycles.add([...path.sublist(start), next].join(' -> '));
        } else {
          dfs(next);
        }
      }

      visiting.remove(node);
      path.removeLast();
      visited.add(node);
    }

    for (final node in edges.keys.toList()..sort()) {
      dfs(node);
    }

    final sortedCycles = cycles.toList()..sort();

    expect(
      sortedCycles,
      isEmpty,
      reason:
          'the feature dependency graph must be acyclic:\n${sortedCycles.join('\n')}',
    );
  });

  test('nothing outside a feature imports its internals', () {
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      final owner = _featureOf(self);

      for (final target in _localTargets(file)) {
        if (target == null) continue;
        final feature = _featureOf(target);
        if (feature == null) continue;
        if (feature == owner) continue;
        final expected = p.join('features', feature, '$feature.dart');
        if (p.equals(target, expected)) continue;
        violations.add('$self -> $target (expected $expected)');
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'only the feature barrel is public:\n${violations.join('\n')}',
    );
  });

  test('shared/ never depends upward', () {
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      if (!p.split(self).first.startsWith('shared')) continue;

      for (final target in _localTargets(file)) {
        if (target == null) continue;
        final top = p.split(target).first;
        if (top == 'features' || top == 'pages' || top == 'app') {
          violations.add('$self -> $target');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'shared/ must not import app/, pages/ or features/:\n'
          '${violations.join('\n')}',
    );
  });

  test('features/ never depends on pages/ or app/', () {
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      if (_featureOf(self) == null) continue;

      for (final target in _localTargets(file)) {
        if (target == null) continue;
        final top = p.split(target).first;
        if (top == 'pages' || top == 'app') violations.add('$self -> $target');
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'features/ must not import pages/ or app/:\n'
          '${violations.join('\n')}',
    );
  });

  test('transport types stay inside data/ and shared/network/', () {
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      final parts = p.split(self);
      final inDataLayer = parts.contains('data');
      final inNetwork = p.equals(
        p.join(parts[0], parts.length > 1 ? parts[1] : ''),
        p.join('shared', 'network'),
      );
      if (inDataLayer || inNetwork) continue;

      for (final target in _localTargets(file)) {
        if (target == null) continue;
        if (p.equals(target, p.join('shared', 'network', 'dio_client.dart'))) {
          violations.add('$self -> $target');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Dio belongs to data/:\n${violations.join('\n')}',
    );
  });
}
