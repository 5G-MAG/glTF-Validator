import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _ext = '/scenes/0/extensions/MPEG_animation_timing';

Map<String, Object> _accessor(int componentType, String type) =>
    <String, Object>{
      'bufferView': 0,
      'componentType': componentType,
      'count': 2,
      'type': type,
    };

/// A file whose scene has the extension [extension], with these accessors:
/// 0 BYTE SCALAR, 1 FLOAT SCALAR, 2 BYTE VEC2, 3 UNSIGNED_BYTE SCALAR.
Map<String, Object> _asset(Map<String, Object> extension,
    {bool onNode = false}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_animation_timing'],
    'buffers': <Object>[
      <String, Object>{'uri': 'timing.bin', 'byteLength': 64}
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 64}
    ],
    'accessors': <Object>[
      _accessor(5120, 'SCALAR'),
      _accessor(5126, 'SCALAR'),
      _accessor(5120, 'VEC2'),
      _accessor(5121, 'SCALAR'),
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
        if (!onNode)
          'extensions': <String, Object>{'MPEG_animation_timing': extension},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'name': 'n',
        if (onNode)
          'extensions': <String, Object>{'MPEG_animation_timing': extension},
      }
    ],
  };
}

// Core observations on the minimal file, not about the extension.
const List<String> _notes = <String>['NODE_EMPTY', 'UNUSED_OBJECT'];

/// The issues of a file as `CODE pointer`.
List<String> _issues(Map<String, Object> asset) {
  final context = Context();
  Gltf.fromMap(asset, context);
  return <String>[
    for (final issue in context.issues)
      if (!_notes.contains(issue.type.code))
        '${issue.type.code} ${issue.pointer}'
  ];
}

void main() {
  group('the accessor (clause 5.5.2.2)', () {
    test('BYTE SCALAR is accepted', () {
      expect(_issues(_asset(<String, Object>{'accessor': 0})), isEmpty);
    });

    test('another componentType or type is reported', () {
      for (final index in [1, 2, 3]) {
        expect(_issues(_asset(<String, Object>{'accessor': index})),
            ['MPEG_ACCESSOR_FORMAT $_ext/accessor'],
            reason: 'accessor $index');
      }
    });

    test('must exist', () {
      expect(_issues(_asset(<String, Object>{'accessor': 4})),
          ['UNRESOLVED_REFERENCE $_ext/accessor']);
    });

    test('is required and an index', () {
      expect(_issues(_asset(<String, Object>{})),
          ['UNDEFINED_PROPERTY $_ext']);
      expect(_issues(_asset(<String, Object>{'accessor': -1})),
          ['INVALID_INDEX $_ext/accessor']);
      expect(_issues(_asset(<String, Object>{'accessor': 'a'})),
          ['TYPE_MISMATCH $_ext/accessor']);
    });

    test('is marked as used', () {
      final context = Context();
      final gltf =
          Gltf.fromMap(_asset(<String, Object>{'accessor': 0}), context);
      expect(gltf.accessors[0].isUsed, isTrue);
      expect(gltf.accessors[1].isUsed, isFalse);
    });
  });

  test('an unknown member is reported', () {
    expect(_issues(_asset(<String, Object>{'accessor': 0, 'unknown': 1})),
        ['UNEXPECTED_PROPERTY $_ext/unknown']);
  });

  test('the extension is only allowed on a scene (clause 5.5.2.1)', () {
    expect(_issues(_asset(<String, Object>{'accessor': 0}, onNode: true)), [
      'UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_animation_timing'
    ]);
  });

  test('malformed values do not stop the validator', () {
    expectParsesAnyValue(_asset(<String, Object>{'accessor': 0}), [
      ['scenes', 0, 'extensions', 'MPEG_animation_timing'],
    ]);
  });
}
