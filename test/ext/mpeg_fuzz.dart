import 'dart:convert';

import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:test/test.dart';

/// Values of other types that replace, one at a time, each value found under
/// the objects of [roots] (paths into [asset]), and each key is removed in
/// turn. The result is parsed with and without validation; an exception is a
/// failure.
void expectParsesAnyValue(
    Map<String, Object> asset, List<List<Object>> roots) {
  const replacements = <Object>[
    null,
    'x',
    -1,
    1.5,
    1e20,
    true,
    <Object>[],
    <Object>[null],
    <Object>[1, 'a'],
    <String, Object>{},
  ];

  Object at(Object json, List<Object> path) {
    var node = json;
    for (final step in path) {
      node = node is List ? node[step as int] : (node as Map)[step];
    }
    return node;
  }

  void collect(Object value, List<Object> path, List<List<Object>> out) {
    out.add(path);
    if (value is Map) {
      value.forEach((Object k, Object v) => collect(v, [...path, k], out));
    } else if (value is List) {
      for (var i = 0; i < value.length; i++) {
        collect(value[i], [...path, i], out);
      }
    }
  }

  final paths = <List<Object>>[];
  for (final root in roots) {
    collect(at(asset, root), root, paths);
  }

  for (final path in paths) {
    final variants = <Object>[...replacements, #remove];
    for (final replacement in variants) {
      final copy = jsonDecode(jsonEncode(asset)) as Map<String, Object>;
      final parent = at(copy, path.sublist(0, path.length - 1));
      final key = path.last;
      if (replacement == #remove) {
        if (parent is Map) {
          parent.remove(key);
        } else {
          (parent as List).removeAt(key as int);
        }
      } else if (parent is Map) {
        parent[key as String] = replacement;
      } else {
        (parent as List)[key as int] = replacement;
      }
      for (final validate in [true, false]) {
        try {
          Gltf.fromMap(copy, Context(validate: validate));
        } catch (e, stack) {
          fail('$path -> $replacement (validate: $validate) threw $e\n$stack');
        }
      }
    }
  }
}
