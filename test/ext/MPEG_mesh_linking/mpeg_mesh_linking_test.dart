import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _ext = '/meshes/0/extensions/MPEG_mesh_linking';

Map<String, Object> _accessor(int componentType, String type,
        [Map<String, Object> more]) =>
    <String, Object>{
      'bufferView': 0,
      'componentType': componentType,
      'count': 2,
      'type': type,
      ...?more,
    };

/// A file whose mesh 0 has the extension [extension]; mesh 1 is a shadow mesh.
/// Accessors: 0 FLOAT VEC3 (positions), 1 UNSIGNED_INT SCALAR,
/// 2 FLOAT MAT4, 3 FLOAT SCALAR, 4 UNSIGNED_BYTE SCALAR, 5 FLOAT VEC2,
/// 6 FLOAT VEC4, 7 BYTE SCALAR, 8 UNSIGNED_SHORT MAT4.
Map<String, Object> _asset(Map<String, Object> extension,
    {bool onNode = false}) {
  final positions = <String, Object>{
    'attributes': <String, Object>{'POSITION': 0}
  };
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_mesh_linking'],
    'buffers': <Object>[
      <String, Object>{'uri': 'mesh.bin', 'byteLength': 4096}
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 4096}
    ],
    'accessors': <Object>[
      _accessor(5126, 'VEC3', <String, Object>{
        'min': <Object>[0, 0, 0],
        'max': <Object>[1, 1, 1],
      }),
      _accessor(5125, 'SCALAR'),
      _accessor(5126, 'MAT4'),
      _accessor(5126, 'SCALAR'),
      _accessor(5121, 'SCALAR'),
      _accessor(5126, 'VEC2'),
      _accessor(5126, 'VEC4'),
      _accessor(5120, 'SCALAR'),
      _accessor(5123, 'MAT4'),
    ],
    'meshes': <Object>[
      <String, Object>{
        'primitives': <Object>[positions],
        if (!onNode)
          'extensions': <String, Object>{'MPEG_mesh_linking': extension},
      },
      <String, Object>{
        'primitives': <Object>[positions],
      },
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'mesh': 0,
        if (onNode)
          'extensions': <String, Object>{'MPEG_mesh_linking': extension},
      }
    ],
  };
}

Map<String, Object> _linking([Map<String, Object> more]) => <String, Object>{
      'correspondence': 1,
      'mesh': 1,
      'pose': 2,
      ...?more,
    };

// Core observations on the minimal file, not about the extension.
const List<String> _notes = <String>[
  'NODE_EMPTY',
  'UNUSED_OBJECT',
  'BUFFER_VIEW_TARGET_MISSING',
  'MESH_PRIMITIVE_INCOMPATIBLE_MODE',
];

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
  test('a link with and without weights has no issue', () {
    expect(_issues(_asset(_linking())), isEmpty);
    expect(_issues(_asset(_linking(<String, Object>{'weights': 3}))), isEmpty);
  });

  group('the correspondence accessor is SCALAR (clause 5.3.2.2)', () {
    test('any componentType is accepted, the componentType is not checked', () {
      for (final index in [1, 3, 4, 7]) {
        expect(
            _issues(_asset(_linking(<String, Object>{'correspondence': index}))),
            isEmpty,
            reason: 'accessor $index');
      }
    });

    test('another type is reported', () {
      for (final index in [2, 5, 6]) {
        expect(
            _issues(_asset(_linking(<String, Object>{'correspondence': index}))),
            ['MPEG_ACCESSOR_FORMAT $_ext/correspondence'],
            reason: 'accessor $index');
      }
    });
  });

  group('the pose accessor is FLOAT MAT4 (clause 5.3.2.2)', () {
    test('another type or componentType is reported', () {
      for (final index in [3, 6, 1, 8]) {
        expect(_issues(_asset(_linking(<String, Object>{'pose': index}))),
            ['MPEG_ACCESSOR_FORMAT $_ext/pose'],
            reason: 'accessor $index');
      }
    });
  });

  group('the weights accessor is FLOAT SCALAR (clause 5.3.2.2)', () {
    test('another type or componentType is reported', () {
      for (final index in [2, 4, 7, 5]) {
        expect(_issues(_asset(_linking(<String, Object>{'weights': index}))),
            ['MPEG_ACCESSOR_FORMAT $_ext/weights'],
            reason: 'accessor $index');
      }
    });
  });

  group('the shadow mesh (clause 5.3.2.2)', () {
    test('must be an item of the meshes array', () {
      expect(_issues(_asset(_linking(<String, Object>{'mesh': 2}))),
          ['UNRESOLVED_REFERENCE $_ext/mesh']);
    });

    test('is marked as used', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(_linking()), context);
      expect(gltf.meshes[1].isUsed, isTrue);
    });
  });

  test('accessors that do not exist are reported', () {
    expect(
        _issues(_asset(_linking(<String, Object>{
          'correspondence': 9,
          'pose': 9,
          'weights': 9
        }))),
        [
          'UNRESOLVED_REFERENCE $_ext/correspondence',
          'UNRESOLVED_REFERENCE $_ext/pose',
          'UNRESOLVED_REFERENCE $_ext/weights',
        ]);
  });

  group('the members (Table 12)', () {
    test('correspondence, mesh and pose are required', () {
      for (final member in ['correspondence', 'mesh', 'pose']) {
        final e = _linking()..remove(member);
        expect(_issues(_asset(e)), ['UNDEFINED_PROPERTY $_ext'],
            reason: 'without $member');
      }
    });

    test('they are indices', () {
      expect(_issues(_asset(_linking(<String, Object>{'pose': -1}))),
          ['INVALID_INDEX $_ext/pose']);
      expect(_issues(_asset(_linking(<String, Object>{'mesh': 'a'}))),
          ['TYPE_MISMATCH $_ext/mesh']);
    });

    test('an unknown member is reported', () {
      expect(_issues(_asset(_linking(<String, Object>{'unknown': 1}))),
          ['UNEXPECTED_PROPERTY $_ext/unknown']);
    });
  });

  test('the extension is only allowed on a mesh (clause 5.3.2.1)', () {
    expect(_issues(_asset(_linking(), onNode: true)), [
      'UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_mesh_linking'
    ]);
  });

  test('malformed values do not stop the validator', () {
    expectParsesAnyValue(
        _asset(_linking(<String, Object>{'weights': 3})), [
      ['meshes', 0, 'extensions', 'MPEG_mesh_linking'],
    ]);
  });
}
