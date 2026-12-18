import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/ext/MPEG_haptic/mpeg_haptic.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _haptic = '/extensions/MPEG_haptic';
const String _mat = '/extensions/MPEG_haptic_material';

Map<String, Object> _texture([Map<String, Object> more]) => <String, Object>{
      'texture': <String, Object>{'index': 0},
      'type': 'High_Resolution',
      ...?more,
    };

Map<String, Object> _material([Map<String, Object> more]) => <String, Object>{
      'haptic': 0,
      'stiffness': <Object>[_texture()],
      ...?more,
    };

/// A file with a haptic object (accessors 0 and 1), one haptic material, one
/// texture, and a mesh with the extension [mesh]. [root] replaces the file
/// level extensions.
Map<String, Object> _asset(
    {Map<String, Object> hapticObject,
    Map<String, Object> material,
    Map<String, Object> mesh,
    Map<String, Object> root}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_haptic', 'MPEG_haptic_material'],
    'extensions': root ??
        <String, Object>{
          'MPEG_haptic': <String, Object>{
            'hapticObjects': <Object>[
              hapticObject ??
                  <String, Object>{
                    'accessors': <Object>[0, 1]
                  }
            ]
          },
          'MPEG_haptic_material': <String, Object>{
            'materials': <Object>[material ?? _material()]
          },
        },
    'images': <Object>[
      <String, Object>{'uri': 'h.png'}
    ],
    'textures': <Object>[
      <String, Object>{'source': 0}
    ],
    'buffers': <Object>[
      <String, Object>{'uri': 'h.bin', 'byteLength': 256}
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 256, 'target': 34962}
    ],
    'accessors': <Object>[
      for (var i = 0; i < 2; i++)
        <String, Object>{
          'bufferView': 0,
          'componentType': 5121,
          'count': 4,
          'type': 'SCALAR'
        },
      <String, Object>{
        'bufferView': 0,
        'componentType': 5126,
        'count': 3,
        'type': 'VEC3',
        'min': <Object>[0, 0, 0],
        'max': <Object>[1, 1, 1]
      },
    ],
    'meshes': <Object>[
      <String, Object>{
        'primitives': <Object>[
          <String, Object>{
            'attributes': <String, Object>{'POSITION': 2}
          }
        ],
        'extensions': <String, Object>{
          'MPEG_haptic_material': mesh ??
              <String, Object>{'hapticMaterialIndex': 0}
        },
      }
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0]
      }
    ],
    'nodes': <Object>[
      <String, Object>{'mesh': 0}
    ],
  };
}

// Core observations on the minimal file, not about the extensions.
const List<String> _notes = <String>[
  'NODE_EMPTY',
  'UNUSED_OBJECT',
  'MESH_PRIMITIVE_INCOMPATIBLE_MODE'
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
  test('haptic objects, a material and a mesh that refers to it', () {
    expect(_issues(_asset()), isEmpty);
  });

  group('MPEG_haptic (Tables 72 and 73)', () {
    test('the accessors must exist and are marked as used', () {
      expect(
          _issues(_asset(hapticObject: <String, Object>{
            'accessors': <Object>[0, 5]
          })),
          ['UNRESOLVED_REFERENCE $_haptic/hapticObjects/0/accessors/1']);
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      expect(gltf.accessors[0].isUsed, isTrue);
      expect(gltf.accessors[1].isUsed, isTrue);
      expect(gltf.accessors[2].isUsed, isTrue);
    });

    test('the members are optional; an unknown member is reported', () {
      expect(
          _issues(_asset(root: <String, Object>{
            'MPEG_haptic': <String, Object>{},
            'MPEG_haptic_material': <String, Object>{
              'materials': <Object>[
                <String, Object>{}
              ]
            },
          })),
          isEmpty);
      expect(
          _issues(_asset(hapticObject: <String, Object>{
            'accessors': <Object>[0],
            'unknown': 1
          })),
          ['UNEXPECTED_PROPERTY $_haptic/hapticObjects/0/unknown']);
    });
  });

  group('MPEG_haptic_material, the materials (Tables 76 and 77)', () {
    test('materials is required and not empty', () {
      expect(
          _issues(_asset(root: <String, Object>{
            'MPEG_haptic_material': <String, Object>{}
          })),
          ['UNDEFINED_PROPERTY $_mat', 'UNRESOLVED_REFERENCE /meshes/0/extensions/MPEG_haptic_material/hapticMaterialIndex']);
      expect(
          _issues(_asset(root: <String, Object>{
            'MPEG_haptic_material': <String, Object>{
              'materials': <Object>[]
            }
          })),
          [
            'EMPTY_ENTITY $_mat/materials',
            'UNRESOLVED_REFERENCE /meshes/0/extensions/MPEG_haptic_material/hapticMaterialIndex'
          ]);
    });

    test('haptic must be an element of hapticObjects', () {
      expect(_issues(_asset(material: _material(<String, Object>{'haptic': 3}))),
          ['UNRESOLVED_REFERENCE $_mat/materials/0/haptic']);
    });

    test('haptic needs MPEG_haptic', () {
      expect(
          _issues(_asset(root: <String, Object>{
            'MPEG_haptic_material': <String, Object>{
              'materials': <Object>[_material()]
            }
          })),
          ['UNSATISFIED_DEPENDENCY $_mat/materials/0']);
    });

    test('every haptic property is an array of textures', () {
      for (final property in [
        'stiffness',
        'friction',
        'vibrotactileTexture',
        'temperature',
        'vibration',
        'custom'
      ]) {
        expect(
            _issues(_asset(material: <String, Object>{
              property: <Object>[_texture(), _texture(<String, Object>{'type': 'Other'})]
            })),
            isEmpty,
            reason: property);
        expect(
            _issues(_asset(material: <String, Object>{
              property: <Object>[
                <String, Object>{'type': 'Other'}
              ]
            })),
            ['UNDEFINED_PROPERTY $_mat/materials/0/$property/0'],
            reason: property);
      }
    });

    test('the texture type is one of four, in either spelling', () {
      for (final type in [
        'High_Resolution',
        'Low_Resolution',
        'Reference',
        'Other',
        'HIGH_RESOLUTION',
        'LOW_RESOLUTION',
        'REFERENCE',
        'OTHER'
      ]) {
        expect(
            _issues(_asset(material: <String, Object>{
              'friction': <Object>[_texture(<String, Object>{'type': type})]
            })),
            isEmpty,
            reason: type);
      }
      expect(
          _issues(_asset(material: <String, Object>{
            'friction': <Object>[_texture(<String, Object>{'type': 'Medium'})]
          })),
          ['VALUE_NOT_IN_LIST $_mat/materials/0/friction/0/type']);
    });

    test('type and texture are required', () {
      for (final member in ['texture', 'type']) {
        final t = _texture()..remove(member);
        expect(
            _issues(_asset(material: <String, Object>{
              'stiffness': <Object>[t]
            })),
            ['UNDEFINED_PROPERTY $_mat/materials/0/stiffness/0'],
            reason: 'without $member');
      }
    });

    test('the texture must exist and is marked as used', () {
      expect(
          _issues(_asset(material: <String, Object>{
            'stiffness': <Object>[
              <String, Object>{
                'texture': <String, Object>{'index': 4},
                'type': 'Other'
              }
            ]
          })),
          ['UNRESOLVED_REFERENCE $_mat/materials/0/stiffness/0/texture/index']);
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      expect(gltf.textures[0].isUsed, isTrue);
    });

    test('an unknown member is reported', () {
      expect(_issues(_asset(material: _material(<String, Object>{'unknown': 1}))),
          ['UNEXPECTED_PROPERTY $_mat/materials/0/unknown']);
    });
  });

  group('MPEG_haptic_material on a mesh', () {
    test('hapticMaterialIndex must be an item of the materials', () {
      expect(
          _issues(_asset(mesh: <String, Object>{'hapticMaterialIndex': 2})),
          [
            'UNRESOLVED_REFERENCE /meshes/0/extensions/MPEG_haptic_material/hapticMaterialIndex'
          ]);
    });

    test('hapticMaterialIndex is required and an index', () {
      expect(_issues(_asset(mesh: <String, Object>{})),
          ['UNDEFINED_PROPERTY /meshes/0/extensions/MPEG_haptic_material']);
      expect(_issues(_asset(mesh: <String, Object>{'hapticMaterialIndex': -1})), [
        'INVALID_INDEX /meshes/0/extensions/MPEG_haptic_material/hapticMaterialIndex'
      ]);
    });
  });

  test('placement: MPEG_haptic is only allowed at the glTF file level', () {
    final asset = _asset();
    ((asset['nodes'] as List)[0] as Map<String, Object>)['extensions'] =
        <String, Object>{
      'MPEG_haptic': <String, Object>{}
    };
    expect(_issues(asset),
        ['UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_haptic']);
  });

  test('malformed values do not stop the validator', () {
    expectParsesAnyValue(
        _asset(
            hapticObject: <String, Object>{
              'accessors': <Object>[0, 1]
            },
            material: _material(<String, Object>{
              'friction': <Object>[_texture(<String, Object>{'type': 'Reference'})]
            })),
        [
          ['extensions', 'MPEG_haptic'],
          ['extensions', 'MPEG_haptic_material'],
          ['meshes', 0, 'extensions', 'MPEG_haptic_material'],
        ]);
  });

  test('the objects are readable', () {
    final context = Context();
    final gltf = Gltf.fromMap(_asset(), context);
    final h = gltf.extensions['MPEG_haptic'] as MPEGHaptic;
    expect(h.hapticObjects, hasLength(1));
  });
}
