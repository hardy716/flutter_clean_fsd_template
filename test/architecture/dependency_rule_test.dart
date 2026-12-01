@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _package = 'flutter_clean_fsd_template';

/// One `import` or `export` directive, resolved.
///
/// [uris] holds **every** URI in the directive, not just the first: a
/// conditional import names two or more, and reading only the first is a
/// bypass (`import 'ok.dart' if (dart.library.io) '../other/internal.dart';`).
class _Directive {
  _Directive({required this.isExport, required this.uris, required this.shown});

  final bool isExport;

  /// Paths relative to `lib/`. Null entries are outside this package.
  final List<String?> uris;

  /// Names in a `show` clause; empty when the directive has none.
  final Set<String> shown;
}

/// Source with comments removed, so a directive inside a comment is not read
/// as a real one. Not a Dart parser — a `//`-looking sequence inside a string
/// literal would be mangled — but it removes the whole false-positive class
/// that matters here. The accepted limitation is documented in
/// `docs/decisions/004-architecture-test-scope.md`.
String _stripComments(String source) {
  final withoutBlocks = source.replaceAll(
    RegExp(r'/\*.*?\*/', dotAll: true),
    '',
  );
  return withoutBlocks
      .split('\n')
      .map((line) => line.replaceFirst(RegExp(r'//.*$'), ''))
      .join('\n');
}

String? _toLibRelative(String uri, String fileDir, String libDir) {
  if (uri.startsWith('package:$_package/')) {
    return uri.substring('package:$_package/'.length);
  }
  if (uri.startsWith('package:') || uri.startsWith('dart:')) return null;
  // Relative: resolve against the importing file, then relativize to lib/.
  // Escapes out of lib/ come back with a leading '..'.
  return p.relative(p.normalize(p.join(fileDir, uri)), from: libDir);
}

Iterable<_Directive> _directivesOf(File file, String libDir) {
  final fileDir = p.dirname(file.path);
  final source = _stripComments(file.readAsStringSync());

  // Whole directive, from the keyword to the terminating ';'.
  final directive = RegExp(
    r'^\s*(import|export)\s+([^;]+);',
    multiLine: true,
    dotAll: true,
  );
  final stringLiteral = RegExp(r"""['"]([^'"]+)['"]""");
  final showClause = RegExp(r'\bshow\s+([A-Za-z0-9_,\s$]+)');

  return directive.allMatches(source).map((m) {
    final body = m.group(2)!;
    final uris = stringLiteral
        .allMatches(body)
        .map((u) => _toLibRelative(u.group(1)!, fileDir, libDir))
        .toList();

    final show = showClause.firstMatch(body);
    final shown = show == null
        ? <String>{}
        : show
              .group(1)!
              .split(',')
              .map((n) => n.trim())
              .where((n) => n.isNotEmpty)
              .toSet();

    return _Directive(
      isExport: m.group(1) == 'export',
      uris: uris,
      shown: shown,
    );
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

/// 'pages/order/widgets/x.dart' -> 'order'; null when not in a page.
String? _pageOf(String libRelative) {
  final parts = p.split(libRelative);
  if (parts.length < 2 || parts.first != 'pages') return null;
  return parts[1];
}

/// Which inner layer of a feature a file sits in: 'domain', 'data',
/// 'presentation', or null (the barrel itself, or an unrecognised folder).
String? _featureLayerOf(String libRelative) {
  final parts = p.split(libRelative);
  if (parts.length < 3 || parts.first != 'features') return null;
  const layers = {'domain', 'data', 'presentation'};
  return layers.contains(parts[2]) ? parts[2] : null;
}

void main() {
  final libFiles = _dartFilesUnder('lib');
  final libDir = p.join(Directory.current.path, 'lib');

  /// Every local target of [file], flattened across conditional URIs.
  Iterable<String> localTargets(File file) =>
      _directivesOf(file, libDir).expand((d) => d.uris).whereType<String>();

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

      for (final target in localTargets(file)) {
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

      for (final target in localTargets(file)) {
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

  test('a feature barrel never exposes a notifier provider', () {
    // The barrel comment in each feature claims that `show` restricts names
    // but not capabilities, so the notifier provider is kept private. Without
    // this test that claim was a convention: adding
    // `export 'presentation/notifiers/x_notifier.dart';` to a barrel handed
    // every outside layer `.notifier` and every mutating method, and the suite
    // stayed green.
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      final feature = _featureOf(self);
      if (feature == null) continue;
      if (!p.equals(self, p.join('features', feature, '$feature.dart'))) {
        continue; // only the barrel is the public surface
      }

      for (final directive in _directivesOf(file, libDir)) {
        if (!directive.isExport) continue;

        for (final leaked in directive.shown.where(
          (name) => name.endsWith('NotifierProvider'),
        )) {
          violations.add('$self shows $leaked');
        }

        final targetsNotifiers = directive.uris.whereType<String>().any(
          (uri) => p.split(uri).contains('notifiers'),
        );
        if (targetsNotifiers && directive.shown.isEmpty) {
          violations.add(
            '$self exports ${directive.uris.whereType<String>().join(", ")} '
            'with no `show` clause',
          );
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'a barrel may expose read-only projections and intent-named actions, '
          'never a notifier provider:\n${violations.join('\n')}',
    );
  });

  test('inside a feature, domain depends on nothing and data never sees '
      'presentation', () {
    // The feature-internal direction is presentation -> domain <- data, with
    // data -> domain allowed and nothing pointing back up. Without this test a
    // `domain/` entity could import the repository it is supposed to be
    // independent of.
    const forbidden = {
      'domain': {'data', 'presentation'},
      'data': {'presentation'},
    };
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      final owner = _featureOf(self);
      final layer = _featureLayerOf(self);
      if (owner == null || layer == null) continue;

      final banned = forbidden[layer];
      if (banned == null) continue;

      for (final target in localTargets(file)) {
        if (_featureOf(target) != owner) continue;
        final targetLayer = _featureLayerOf(target);
        if (targetLayer != null && banned.contains(targetLayer)) {
          violations.add('$self -> $target ($layer must not see $targetLayer)');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'feature-internal dependencies point inward:\n'
          '${violations.join('\n')}',
    );
  });

  test('one page never imports another page', () {
    // Pages are leaves of the graph: each assembles features for one route.
    // A page importing another page is the assembly layer growing its own
    // dependency graph, which is the thing features/ exists to hold.
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      final owner = _pageOf(self);
      if (owner == null) continue;

      for (final target in localTargets(file)) {
        final targetPage = _pageOf(target);
        if (targetPage == null || targetPage == owner) continue;
        violations.add('$self -> $target');
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'a page may not depend on another page; share through features/ or '
          'shared/ instead:\n${violations.join('\n')}',
    );
  });

  test('shared/ never depends upward', () {
    final violations = <String>[];

    for (final file in libFiles) {
      final self = p.relative(file.path, from: libDir);
      if (!p.split(self).first.startsWith('shared')) continue;

      for (final target in localTargets(file)) {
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

      for (final target in localTargets(file)) {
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

      for (final target in localTargets(file)) {
        if (p.equals(target, p.join('shared', 'network', 'api_client.dart'))) {
          violations.add('$self -> $target');
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'ApiClient/ApiException belong to data/:\n${violations.join('\n')}',
    );
  });
}
