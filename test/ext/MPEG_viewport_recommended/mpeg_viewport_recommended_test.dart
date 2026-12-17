import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/ext/MPEG_viewport_recommended/mpeg_viewport_recommended.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _ext = '/scenes/0/extensions/MPEG_viewport_recommended';
const String _info = 'MPEG_VIEWPORT_RECOMMENDED_SCHEMA_TEXT $_ext';

Map<String, Object> _accessor(int componentType, String type) =>
    <String, Object>{
      'bufferView': 0,
      'componentType': componentType,
      'count': 2,
      'type': type,
    };

/// A file whose scene has the extension [extension], with these accessors:
/// 0 FLOAT VEC3, 1 FLOAT VEC4, 2 FLOAT VEC4, 3 BYTE SCALAR, 4 FLOAT SCALAR,
/// 5 UNSIGNED_BYTE VEC3.
Map<String, Object> _asset(Map<String, Object> extension,
    {bool onNode = false}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_viewport_recommended'],
    'buffers': <Object>[
      <String, Object>{'uri': 'viewport.bin', 'byteLength': 256}
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 256}
    ],
    'accessors': <Object>[
      _accessor(5126, 'VEC3'),
      _accessor(5126, 'VEC4'),
      _accessor(5126, 'VEC4'),
      _accessor(5120, 'SCALAR'),
      _accessor(5126, 'SCALAR'),
      _accessor(5121, 'VEC3'),
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
        if (!onNode)
          'extensions': <String, Object>{
            'MPEG_viewport_recommended': extension
          },
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'name': 'n',
        if (onNode)
          'extensions': <String, Object>{
            'MPEG_viewport_recommended': extension
          },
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
  group('a viewport of Table 19, as the extension object', () {
    test('with accessors of the stated formats has the information only', () {
      expect(
          _issues(_asset(<String, Object>{
            'name': 'front',
            'translation': 0,
            'rotation': 1,
            'type': 'perspective',
            'parameters': 2,
          })),
          [_info]);
    });

    test('the information is not a warning', () {
      final context = Context();
      Gltf.fromMap(
          _asset(<String, Object>{'translation': 0, 'rotation': 1}), context);
      expect(context.errors, isEmpty);
      expect(context.warnings, isEmpty);
    });

    test('translation must be FLOAT VEC3 (clause 5.5.1.2)', () {
      expect(_issues(_asset(<String, Object>{'translation': 1})),
          [_info, 'MPEG_ACCESSOR_FORMAT $_ext/translation']);
      expect(_issues(_asset(<String, Object>{'translation': 5})),
          [_info, 'MPEG_ACCESSOR_FORMAT $_ext/translation']);
      expect(_issues(_asset(<String, Object>{'translation': 3})),
          [_info, 'MPEG_ACCESSOR_FORMAT $_ext/translation']);
    });

    test('rotation must be FLOAT VEC4 (clause 5.5.1.2)', () {
      expect(_issues(_asset(<String, Object>{'rotation': 0})),
          [_info, 'MPEG_ACCESSOR_FORMAT $_ext/rotation']);
      expect(_issues(_asset(<String, Object>{'rotation': 4})),
          [_info, 'MPEG_ACCESSOR_FORMAT $_ext/rotation']);
    });

    test('parameters must be FLOAT VEC4 (clause 5.5.1.2)', () {
      expect(_issues(_asset(<String, Object>{'parameters': 0})),
          [_info, 'MPEG_ACCESSOR_FORMAT $_ext/parameters']);
      expect(_issues(_asset(<String, Object>{'parameters': 1})), [_info]);
    });

    test('all three are checked', () {
      expect(
          _issues(_asset(<String, Object>{
            'translation': 1,
            'rotation': 0,
            'parameters': 3
          })),
          [
            _info,
            'MPEG_ACCESSOR_FORMAT $_ext/translation',
            'MPEG_ACCESSOR_FORMAT $_ext/rotation',
            'MPEG_ACCESSOR_FORMAT $_ext/parameters',
          ]);
    });

    test('an accessor that does not exist is reported', () {
      expect(_issues(_asset(<String, Object>{'translation': 9})),
          [_info, 'UNRESOLVED_REFERENCE $_ext/translation']);
    });

    test('the accessors are marked as used', () {
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(<String, Object>{'translation': 0, 'rotation': 1}), context);
      expect(gltf.accessors[0].isUsed, isTrue);
      expect(gltf.accessors[1].isUsed, isTrue);
      expect(gltf.accessors[2].isUsed, isFalse);
    });
  });

  group('the viewports of the schema file', () {
    test('with accessors of the stated formats have no issue', () {
      expect(
          _issues(_asset(<String, Object>{
            'viewports': <Object>[
              <String, Object>{'translation': 0, 'rotation': 1, 'parameters': 2},
              <String, Object>{'name': 'back'},
            ]
          })),
          isEmpty);
    });

    test('are checked one by one', () {
      expect(
          _issues(_asset(<String, Object>{
            'viewports': <Object>[
              <String, Object>{'translation': 0},
              <String, Object>{'translation': 1, 'rotation': 0},
            ]
          })),
          [
            'MPEG_ACCESSOR_FORMAT $_ext/viewports/1/translation',
            'MPEG_ACCESSOR_FORMAT $_ext/viewports/1/rotation',
          ]);
    });

    test('may not be empty', () {
      expect(_issues(_asset(<String, Object>{'viewports': <Object>[]})),
          ['EMPTY_ENTITY $_ext/viewports']);
    });
  });

  group('the members', () {
    test('type is a string with the default perspective', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(<String, Object>{}), context);
      final v = (gltf.scenes[0].extensions['MPEG_viewport_recommended']
              as MPEGViewportRecommended)
          .viewport;
      expect(v.type, 'perspective');
      expect(_issues(_asset(<String, Object>{'type': 1})),
          ['TYPE_MISMATCH $_ext/type', _info]);
    });

    test('an accessor reference is an index', () {
      expect(_issues(_asset(<String, Object>{'rotation': -1})),
          ['INVALID_INDEX $_ext/rotation', _info]);
      expect(_issues(_asset(<String, Object>{'rotation': 'a'})),
          ['TYPE_MISMATCH $_ext/rotation', _info]);
    });

    test('an unknown member is reported', () {
      expect(_issues(_asset(<String, Object>{'unknown': 1})),
          ['UNEXPECTED_PROPERTY $_ext/unknown', _info]);
      expect(
          _issues(_asset(<String, Object>{
            'viewports': <Object>[
              <String, Object>{'unknown': 1}
            ]
          })),
          ['UNEXPECTED_PROPERTY $_ext/viewports/0/unknown']);
    });
  });

  test('the extension is only allowed on a scene (clause 5.5.1.1)', () {
    expect(_issues(_asset(<String, Object>{'name': 'a'}, onNode: true)), [
      'UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_viewport_recommended'
    ]);
  });

  test('malformed values do not stop the validator', () {
    final asset = _asset(<String, Object>{
      'name': 'front',
      'translation': 0,
      'rotation': 1,
      'type': 'perspective',
      'parameters': 2,
      'viewports': <Object>[
        <String, Object>{
          'name': 'back',
          'translation': 0,
          'rotation': 1,
          'parameters': 2
        }
      ],
    });
    expectParsesAnyValue(asset, [
      ['scenes', 0, 'extensions', 'MPEG_viewport_recommended'],
    ]);
  });
}
