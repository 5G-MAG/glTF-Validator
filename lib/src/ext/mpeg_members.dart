// SPDX-License-Identifier: Apache-2.0
library gltf.extensions.mpeg_members;

import 'package:gltf/src/base/gltf_property.dart';

/// Reads an array of non-negative integers, as the JSON schemas of the MPEG
/// extensions define such an array: an empty array and a repeated value are
/// accepted (the core readers reject both). An element that is not a
/// non-negative integer is reported and read as -1.
List<int> getIndexList(Map<String, Object> map, String name, Context context) {
  final value = map[name];
  if (value is List<Object>) {
    final result = <int>[];
    context.path.add(name);
    for (var i = 0; i < value.length; i++) {
      final Object element = value[i];
      final Object v = element is double && element.floorToDouble() == element
          ? element.toInt()
          : element;
      if (v is int && v >= 0) {
        result.add(v);
      } else {
        result.add(-1);
        context.addIssue(SchemaError.invalidIndex, index: i);
      }
    }
    context.path.removeLast();
    return result;
  }
  if (value != null || map.containsKey(name)) {
    context.addIssue(SchemaError.typeMismatch,
        name: name, args: [value, 'array']);
  }
  return null;
}

/// Reads an integer that need not be an index: any integer is accepted.
/// Returns null when the value is absent or not an integer.
int getInteger(Map<String, Object> map, String name, Context context,
    {bool req = false}) {
  final value = map[name];
  final Object v =
      value is double && value.floorToDouble() == value ? value.toInt() : value;
  if (v is int) {
    return v;
  }
  if (value == null && !map.containsKey(name)) {
    if (req) {
      context.addIssue(SchemaError.undefinedProperty, args: [name]);
    }
  } else {
    context.addIssue(SchemaError.typeMismatch,
        name: name, args: [value, 'integer']);
  }
  return null;
}

const Map<int, String> _componentTypeNames = <int, String>{
  5120: 'BYTE',
  5121: 'UNSIGNED_BYTE',
  5122: 'SHORT',
  5123: 'UNSIGNED_SHORT',
  5125: 'UNSIGNED_INT',
  5126: 'FLOAT'
};

/// Resolves the accessor [index] that the property [name] of the current
/// object refers to, marks it as used and checks its format. A format that is
/// null is not checked. Returns null when the accessor does not exist.
Accessor getAccessorOfFormat(Gltf gltf, Context context, int index,
    {String name, int componentType, String type}) {
  if (index == -1) {
    return null;
  }
  final accessor = gltf.accessors[index];
  if (accessor == null) {
    if (context.validate) {
      context.addIssue(LinkError.unresolvedReference,
          name: name, args: [index]);
    }
    return null;
  }
  accessor.markAsUsed();
  if (context.validate &&
      ((componentType != null && accessor.componentType != componentType) ||
          (type != null && accessor.type != type))) {
    context.addIssue(LinkError.mpegAccessorFormat, name: name, args: [
      index,
      componentType == null ? null : _componentTypeNames[componentType],
      type,
      _componentTypeNames[accessor.componentType] ?? accessor.componentType,
      accessor.type
    ]);
  }
  return accessor;
}
