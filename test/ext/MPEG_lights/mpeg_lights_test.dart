import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/ext/MPEG_lights/mpeg_lights.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _tb = '/extensions/MPEG_lights_texture_based';
const String _sceneTb = '/scenes/0/extensions/MPEG_lights_texture_based';
const String _punctual = '/extensions/MPEG_lights_punctual';

Map<String, Object> _light([Map<String, Object> more]) => <String, Object>{
      'irradianceAccessor': 2,
      'specularImages': <Object>[0],
      ...?more,
    };

/// A file with six textures, three accessors (0 FLOAT VEC4, 1 FLOAT SCALAR,
/// 2 FLOAT VEC3) and the root extensions of [root] (extension name to value);
/// the scene has [scene] as MPEG_lights_texture_based when it is given.
Map<String, Object> _asset(Map<String, Object> root,
    {Map<String, Object> scene, bool onNode = false}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>{
      ...root.keys,
      if (scene != null || onNode) 'MPEG_lights_texture_based'
    }.toList(),
    'extensions': root,
    'images': <Object>[
      <String, Object>{'uri': 'a.png'}
    ],
    'textures': <Object>[
      for (var i = 0; i < 6; i++) <String, Object>{'source': 0}
    ],
    'buffers': <Object>[
      <String, Object>{'uri': 'a.bin', 'byteLength': 256}
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 256}
    ],
    'accessors': <Object>[
      <String, Object>{
        'bufferView': 0,
        'componentType': 5126,
        'count': 2,
        'type': 'VEC4'
      },
      <String, Object>{
        'bufferView': 0,
        'componentType': 5126,
        'count': 2,
        'type': 'SCALAR'
      },
      <String, Object>{
        'bufferView': 0,
        'componentType': 5126,
        'count': 2,
        'type': 'VEC3'
      },
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
        if (scene != null)
          'extensions': <String, Object>{'MPEG_lights_texture_based': scene},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'name': 'n',
        if (onNode)
          'extensions': <String, Object>{
            'MPEG_lights_texture_based': <String, Object>{'light': <Object>[0]}
          },
      }
    ],
  };
}

Map<String, Object> _textureBased([Map<String, Object> light]) =>
    <String, Object>{
      'MPEG_lights_texture_based': <String, Object>{
        'lights': <Object>[light ?? _light()]
      }
    };

Map<String, Object> _punctualRoot([Map<String, Object> more, bool khr = true]) =>
    <String, Object>{
      'MPEG_lights_punctual': <String, Object>{
        'light': 0,
        'nature': 'PHYSICAL',
        ...?more
      },
      if (khr)
        'KHR_lights_punctual': <String, Object>{
          'lights': <Object>[
            <String, Object>{'type': 'point'}
          ]
        },
    };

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
  group('MPEG_lights_texture_based, the lights', () {
    test('a light and a scene that refers to it have no issue', () {
      expect(
          _issues(_asset(_textureBased(),
              scene: <String, Object>{'light': <Object>[0]})),
          isEmpty);
    });

    test('irradianceAccessor and specularImages are required', () {
      for (final member in ['irradianceAccessor', 'specularImages']) {
        final l = _light()..remove(member);
        expect(_issues(_asset(_textureBased(l))),
            ['UNDEFINED_PROPERTY $_tb/lights/0'],
            reason: 'without $member');
      }
    });

    test('the defaults of Table 56 are read', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(_textureBased()), context);
      final l = (gltf.extensions['MPEG_lights_texture_based']
              as MPEGLightsTextureBased)
          .lights[0];
      expect(l.nature, 'PHYSICAL');
      expect(l.position, [0, 0, 0]);
      expect(l.projection, 'EQUIRECTANGULAR');
    });

    test('nature, projection and position', () {
      for (final n in ['PHYSICAL', 'VIRTUAL', 'PHYSICAL_VIRTUAL', 'UNSPECIFIED']) {
        expect(_issues(_asset(_textureBased(_light(<String, Object>{'nature': n})))),
            isEmpty,
            reason: n);
      }
      expect(
          _issues(_asset(_textureBased(_light(<String, Object>{'nature': 'REAL'})))),
          ['VALUE_NOT_IN_LIST $_tb/lights/0/nature']);
      expect(
          _issues(_asset(_textureBased(_light(<String, Object>{'projection': 'FISHEYE'})))),
          ['VALUE_NOT_IN_LIST $_tb/lights/0/projection']);
      expect(
          _issues(_asset(_textureBased(_light(<String, Object>{
            'position': <Object>[1, 2]
          })))),
          ['ARRAY_LENGTH_NOT_IN_LIST $_tb/lights/0/position']);
    });

    test('lights is required and not empty; an unknown member is reported', () {
      expect(
          _issues(_asset(<String, Object>{
            'MPEG_lights_texture_based': <String, Object>{}
          })),
          ['UNDEFINED_PROPERTY $_tb']);
      expect(
          _issues(_asset(<String, Object>{
            'MPEG_lights_texture_based': <String, Object>{'lights': <Object>[]}
          })),
          ['EMPTY_ENTITY $_tb/lights']);
      expect(
          _issues(_asset(_textureBased(_light(<String, Object>{'unknown': 1})))),
          ['UNEXPECTED_PROPERTY $_tb/lights/0/unknown']);
    });
  });

  group('the specular images (Table 56)', () {
    List<String> images(List<Object> list, [String projection]) =>
        _issues(_asset(_textureBased(_light(<String, Object>{
          'specularImages': list,
          if (projection != null) 'projection': projection,
        }))));

    test('one or six', () {
      expect(images(<Object>[0]), isEmpty);
      expect(images(<Object>[0, 1, 2, 3, 4, 5], 'CUBEMAP'), isEmpty);
    });

    test('another length is reported', () {
      for (final length in [2, 3, 4, 5]) {
        expect(images(List<Object>.generate(length, (i) => i)),
            ['ARRAY_LENGTH_NOT_IN_LIST $_tb/lights/0/specularImages'],
            reason: '$length');
      }
      expect(images(<Object>[]), ['EMPTY_ENTITY $_tb/lights/0/specularImages']);
    });

    test('six images need the projection CUBEMAP', () {
      final six = <Object>[0, 1, 2, 3, 4, 5];
      expect(images(six),
          ['MPEG_LIGHTS_TEXTURE_BASED_SIX_IMAGES $_tb/lights/0/projection']);
      expect(images(six, 'EQUIRECTANGULAR'),
          ['MPEG_LIGHTS_TEXTURE_BASED_SIX_IMAGES $_tb/lights/0/projection']);
    });

    test('a texture that does not exist is reported, the others are used', () {
      expect(images(<Object>[9]),
          ['UNRESOLVED_REFERENCE $_tb/lights/0/specularImages/0']);
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(_textureBased(_light(<String, Object>{
            'specularImages': <Object>[3]
          }))),
          context);
      expect(gltf.textures[3].isUsed, isTrue);
      expect(gltf.textures[2].isUsed, isFalse);
    });
  });

  group('the accessors of a light', () {
    test('must exist', () {
      for (final member in [
        'rotationAccessor',
        'intensityAccessor',
        'irradianceAccessor'
      ]) {
        expect(
            _issues(_asset(_textureBased(_light(<String, Object>{member: 7})))),
            ['UNRESOLVED_REFERENCE $_tb/lights/0/$member'],
            reason: member);
      }
    });

    test('are marked as used', () {
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(_textureBased(_light(<String, Object>{
            'rotationAccessor': 0,
            'intensityAccessor': 1
          }))),
          context);
      expect(
          [for (final a in gltf.accessors) a.isUsed], [true, true, true]);
    });
  });

  group('the lights of a scene (Table 57)', () {
    test('must be items of the lights array', () {
      expect(
          _issues(_asset(_textureBased(),
              scene: <String, Object>{'light': <Object>[0, 3]})),
          ['UNRESOLVED_REFERENCE $_sceneTb/light/1']);
    });

    test('need the file level extension', () {
      expect(
          _issues(_asset(<String, Object>{},
              scene: <String, Object>{'light': <Object>[0]})),
          ['UNSATISFIED_DEPENDENCY $_sceneTb']);
    });

    test('light is required', () {
      expect(_issues(_asset(_textureBased(), scene: <String, Object>{})),
          ['UNDEFINED_PROPERTY $_sceneTb']);
    });
  });

  group('MPEG_lights_punctual', () {
    test('a light of KHR_lights_punctual has no issue', () {
      expect(_issues(_asset(_punctualRoot())), isEmpty);
    });

    test('light must be an item of the lights of KHR_lights_punctual', () {
      expect(_issues(_asset(_punctualRoot(<String, Object>{'light': 2}))),
          ['UNRESOLVED_REFERENCE $_punctual/light']);
    });

    test('KHR_lights_punctual is needed', () {
      expect(_issues(_asset(_punctualRoot(null, false))),
          ['UNSATISFIED_DEPENDENCY $_punctual']);
    });

    test('light and nature are required, nature is one of four', () {
      for (final member in ['light', 'nature']) {
        final root = _punctualRoot();
        (root['MPEG_lights_punctual'] as Map).remove(member);
        expect(_issues(_asset(root)), ['UNDEFINED_PROPERTY $_punctual'],
            reason: 'without $member');
      }
      expect(
          _issues(_asset(_punctualRoot(<String, Object>{'nature': 'REAL'}))),
          ['VALUE_NOT_IN_LIST $_punctual/nature']);
    });

    test('the accessors exist and are marked as used', () {
      expect(
          _issues(_asset(_punctualRoot(<String, Object>{
            'color_accessor': 9,
            'intensity_accessor': 9,
            'range_accessor': 9
          }))),
          [
            'UNRESOLVED_REFERENCE $_punctual/color_accessor',
            'UNRESOLVED_REFERENCE $_punctual/intensity_accessor',
            'UNRESOLVED_REFERENCE $_punctual/range_accessor',
          ]);
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(_punctualRoot(<String, Object>{'color_accessor': 2})),
          context);
      expect(gltf.accessors[2].isUsed, isTrue);
    });

    test('an unknown member is reported', () {
      expect(_issues(_asset(_punctualRoot(<String, Object>{'unknown': 1}))),
          ['UNEXPECTED_PROPERTY $_punctual/unknown']);
    });
  });

  test('placement: MPEG_lights_texture_based is not allowed on a node', () {
    expect(_issues(_asset(_textureBased(), onNode: true)), [
      'UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_lights_texture_based'
    ]);
  });

  test('malformed values do not stop the validator', () {
    expectParsesAnyValue(
        _asset(
            _textureBased(_light(<String, Object>{
              'name': 'l',
              'nature': 'VIRTUAL',
              'position': <Object>[0, 1, 0],
              'projection': 'CUBEMAP',
              'rotationAccessor': 0,
              'intensityAccessor': 1,
              'specularImages': <Object>[0, 1, 2, 3, 4, 5],
            })),
            scene: <String, Object>{
              'light': <Object>[0]
            }),
        [
          ['extensions', 'MPEG_lights_texture_based'],
          ['scenes', 0, 'extensions', 'MPEG_lights_texture_based'],
        ]);
    expectParsesAnyValue(
        _asset(_punctualRoot(<String, Object>{
          'color_accessor': 0,
          'intensity_accessor': 1,
          'range_accessor': 1
        })),
        [
          ['extensions', 'MPEG_lights_punctual'],
        ]);
  });
}
