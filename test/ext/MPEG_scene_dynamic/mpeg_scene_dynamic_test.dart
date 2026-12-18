import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _ext = '/scenes/0/extensions/MPEG_scene_dynamic';

/// A file whose scene has the extension [extension]; MPEG_media has one media
/// unless [media] is false.
Map<String, Object> _asset(Map<String, Object> extension,
    {bool media = true, bool onNode = false}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>[
      'MPEG_scene_dynamic',
      if (media) 'MPEG_media',
    ],
    if (media)
      'extensions': <String, Object>{
        'MPEG_media': <String, Object>{
          'media': <Object>[
            <String, Object>{
              'alternatives': <Object>[
                <String, Object>{
                  'uri': 'updates.mp4',
                  'mimeType': 'video/mp4'
                }
              ]
            }
          ]
        }
      },
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
        if (!onNode)
          'extensions': <String, Object>{'MPEG_scene_dynamic': extension},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'name': 'n',
        if (onNode)
          'extensions': <String, Object>{'MPEG_scene_dynamic': extension},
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
  group('the media (clause 5.2.4.2)', () {
    test('an item of MPEG_media is accepted, with and without a track', () {
      expect(_issues(_asset(<String, Object>{'media': 0})), isEmpty);
      expect(_issues(_asset(<String, Object>{'media': 0, 'track': 0})),
          isEmpty);
    });

    test('an item that does not exist is reported', () {
      expect(_issues(_asset(<String, Object>{'media': 1})),
          ['UNRESOLVED_REFERENCE $_ext/media']);
    });

    test('MPEG_media is needed', () {
      expect(_issues(_asset(<String, Object>{'media': 0}, media: false)),
          ['UNSATISFIED_DEPENDENCY $_ext']);
    });

    test('is required and an index', () {
      expect(_issues(_asset(<String, Object>{})), ['UNDEFINED_PROPERTY $_ext']);
      expect(_issues(_asset(<String, Object>{'media': -1})),
          ['INVALID_INDEX $_ext/media']);
      expect(_issues(_asset(<String, Object>{'media': 'a'})),
          ['TYPE_MISMATCH $_ext/media']);
    });
  });

  test('track is an index', () {
    expect(_issues(_asset(<String, Object>{'media': 0, 'track': -2})),
        ['INVALID_INDEX $_ext/track']);
  });

  test('an unknown member is reported', () {
    expect(_issues(_asset(<String, Object>{'media': 0, 'unknown': 1})),
        ['UNEXPECTED_PROPERTY $_ext/unknown']);
  });

  test('the extension is only allowed on a scene (clause 5.2.4.1)', () {
    expect(_issues(_asset(<String, Object>{'media': 0}, onNode: true)), [
      'UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_scene_dynamic'
    ]);
  });

  test('malformed values do not stop the validator', () {
    expectParsesAnyValue(_asset(<String, Object>{'media': 0, 'track': 0}), [
      ['scenes', 0, 'extensions', 'MPEG_scene_dynamic'],
    ]);
  });
}
