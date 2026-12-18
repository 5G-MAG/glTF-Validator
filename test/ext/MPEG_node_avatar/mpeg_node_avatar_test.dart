import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _ext = '/nodes/0/extensions/MPEG_node_avatar';

Map<String, Object> _avatar([Map<String, Object> more]) => <String, Object>{
      'type': 'urn:mpeg:sd:2023:avatar',
      'mappings': <Object>[
        <String, Object>{'path': '/avatar/head', 'node': 1},
        <String, Object>{'path': '/avatar/head/left_hand', 'node': 2},
      ],
      ...?more,
    };

/// A file whose node 0 is the avatar with the children 1 and 2; the
/// extension is on the scene instead when [onScene] is true.
Map<String, Object> _asset(Map<String, Object> extension,
    {bool onScene = false}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_node_avatar'],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
        if (onScene)
          'extensions': <String, Object>{'MPEG_node_avatar': extension},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'children': <Object>[1, 2],
        if (!onScene)
          'extensions': <String, Object>{'MPEG_node_avatar': extension},
      },
      <String, Object>{'name': 'head'},
      <String, Object>{'name': 'hand'},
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
  test('an avatar with mappings has no issue', () {
    expect(_issues(_asset(_avatar())), isEmpty);
  });

  group('the type (Table 53)', () {
    test('is required', () {
      final a = _avatar()..remove('type');
      expect(_issues(_asset(a)), ['UNDEFINED_PROPERTY $_ext']);
    });

    test('is a URI', () {
      for (final good in [
        'urn:mpeg:sd:2023:avatar',
        'urn:example:avatar:v1',
        'https://example.com/avatar'
      ]) {
        expect(_issues(_asset(_avatar(<String, Object>{'type': good}))),
            isEmpty,
            reason: good);
      }
      for (final bad in ['avatar', '', 'mpeg avatar', '/avatar']) {
        expect(_issues(_asset(_avatar(<String, Object>{'type': bad}))),
            ['MPEG_NODE_AVATAR_TYPE_NOT_URI $_ext/type'],
            reason: bad);
      }
    });

    test('is a string', () {
      expect(_issues(_asset(_avatar(<String, Object>{'type': 1}))),
          ['TYPE_MISMATCH $_ext/type']);
    });
  });

  group('the mappings (Tables 53 and 54)', () {
    test('are required', () {
      final a = _avatar()..remove('mappings');
      expect(_issues(_asset(a)), ['UNDEFINED_PROPERTY $_ext']);
    });

    test('may be an empty array, as the schema file states no minimum', () {
      expect(_issues(_asset(_avatar(<String, Object>{'mappings': <Object>[]}))),
          isEmpty);
    });

    test('path and node are required', () {
      for (final member in ['path', 'node']) {
        final m = <String, Object>{'path': '/avatar/head', 'node': 1}
          ..remove(member);
        expect(
            _issues(_asset(_avatar(<String, Object>{
              'mappings': <Object>[m]
            }))),
            ['UNDEFINED_PROPERTY $_ext/mappings/0'],
            reason: 'without $member');
      }
    });

    test('the node must exist and is marked as used', () {
      expect(
          _issues(_asset(_avatar(<String, Object>{
            'mappings': <Object>[
              <String, Object>{'path': '/avatar/head', 'node': 5}
            ]
          }))),
          ['UNRESOLVED_REFERENCE $_ext/mappings/0/node']);
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(_avatar(<String, Object>{
            'mappings': <Object>[
              <String, Object>{'path': '/avatar/head', 'node': 1}
            ]
          })),
          context);
      expect(gltf.nodes[1].isUsed, isTrue);
    });

    test('an unknown member is reported', () {
      expect(
          _issues(_asset(_avatar(<String, Object>{
            'mappings': <Object>[
              <String, Object>{'path': '/a', 'node': 1, 'unknown': 1}
            ],
            'unknown': 1,
          }))),
          [
            'UNEXPECTED_PROPERTY $_ext/unknown',
            'UNEXPECTED_PROPERTY $_ext/mappings/0/unknown',
          ]);
    });
  });

  test('the extension is only allowed on a node (clause 8.3.1)', () {
    expect(_issues(_asset(_avatar(), onScene: true)), [
      'UNEXPECTED_EXTENSION_OBJECT /scenes/0/extensions/MPEG_node_avatar'
    ]);
  });

  test('malformed values do not stop the validator', () {
    expectParsesAnyValue(_asset(_avatar()), [
      ['nodes', 0, 'extensions', 'MPEG_node_avatar'],
    ]);
  });
}
