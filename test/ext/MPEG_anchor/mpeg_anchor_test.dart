import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/errors.dart';
import 'package:gltf/src/ext/MPEG_anchor/mpeg_anchor.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _root = '/extensions/MPEG_anchor';

Map<String, Object> _trackable(int type, [Map<String, Object> more]) =>
    <String, Object>{'type': type, ...?more};

Map<String, Object> _anchor([Map<String, Object> more]) =>
    <String, Object>{'trackable': 0, 'requiresAnchoring': true, ...?more};

/// A file with the MPEG_anchor extension at the glTF file level, the anchors
/// of [trackables] and [anchors], and the references of [scene] and [node].
Map<String, Object> _asset(
    {List<Object> trackables,
    List<Object> anchors,
    bool root = true,
    Map<String, Object> scene,
    Map<String, Object> node,
    bool declared = true}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    if (declared) 'extensionsUsed': <Object>['MPEG_anchor'],
    if (root)
      'extensions': <String, Object>{
        'MPEG_anchor': <String, Object>{
          'trackables': trackables ?? <Object>[_trackable(0)],
          'anchors': anchors ?? <Object>[_anchor()],
        }
      },
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0, 1],
        if (scene != null) 'extensions': <String, Object>{'MPEG_anchor': scene},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        if (node != null) 'extensions': <String, Object>{'MPEG_anchor': node},
      },
      <String, Object>{},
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
  group('a file with MPEG_anchor', () {
    test('at scene level has no issue', () {
      expect(
          _issues(_asset(scene: <String, Object>{'anchor': 0})), isEmpty);
    });

    test('at node level has no issue', () {
      expect(_issues(_asset(node: <String, Object>{'anchor': 0})), isEmpty);
    });

    test('is checked when the extension is not declared', () {
      expect(
          _issues(_asset(scene: <String, Object>{'anchor': 0}, declared: false)),
          [
            'UNDECLARED_EXTENSION /scenes/0/extensions/MPEG_anchor',
            'UNDECLARED_EXTENSION /extensions/MPEG_anchor',
          ]);
    });
  });

  group('scene level and node level together (clause 8.1.3)', () {
    test('are reported on both objects', () {
      expect(
          _issues(_asset(
              scene: <String, Object>{'anchor': 0},
              node: <String, Object>{'anchor': 0})),
          [
            'MPEG_ANCHOR_SCENE_AND_NODE /nodes/0/extensions/MPEG_anchor',
            'MPEG_ANCHOR_SCENE_AND_NODE /scenes/0/extensions/MPEG_anchor',
          ]);
    });

    test('several nodes without a scene reference are fine', () {
      final asset = _asset(node: <String, Object>{'anchor': 0});
      ((asset['nodes'] as List)[1] as Map<String, Object>)['extensions'] =
          <String, Object>{
        'MPEG_anchor': <String, Object>{'anchor': 0}
      };
      expect(_issues(asset), isEmpty);
    });
  });

  group('definitions at the glTF file level (clause 8.1.2)', () {
    test('a scene reference without them is reported', () {
      expect(
          _issues(_asset(root: false, scene: <String, Object>{'anchor': 0})),
          ['UNSATISFIED_DEPENDENCY /scenes/0/extensions/MPEG_anchor']);
    });

    test('a node reference without them is reported', () {
      expect(
          _issues(_asset(root: false, node: <String, Object>{'anchor': 0})),
          ['UNSATISFIED_DEPENDENCY /nodes/0/extensions/MPEG_anchor']);
    });

    test('trackables are required; the anchors then have none to refer to', () {
      final asset = _asset();
      ((asset['extensions'] as Map)['MPEG_anchor'] as Map).remove('trackables');
      expect(_issues(asset), [
        'UNDEFINED_PROPERTY $_root',
        'UNRESOLVED_REFERENCE $_root/anchors/0/trackable',
      ]);
    });

    test('anchors are required; a reference then has none to refer to', () {
      final asset = _asset(scene: <String, Object>{'anchor': 0});
      ((asset['extensions'] as Map)['MPEG_anchor'] as Map).remove('anchors');
      expect(_issues(asset), [
        'UNDEFINED_PROPERTY $_root',
        'UNRESOLVED_REFERENCE /scenes/0/extensions/MPEG_anchor/anchor',
      ]);
    });
  });

  group('the anchor of a reference', () {
    test('must be an item of the anchors array', () {
      expect(
          _issues(_asset(scene: <String, Object>{'anchor': 1})),
          ['UNRESOLVED_REFERENCE /scenes/0/extensions/MPEG_anchor/anchor']);
      expect(
          _issues(_asset(node: <String, Object>{'anchor': 7})),
          ['UNRESOLVED_REFERENCE /nodes/0/extensions/MPEG_anchor/anchor']);
    });

    test('is required and must be an index', () {
      expect(_issues(_asset(scene: <String, Object>{})),
          ['UNDEFINED_PROPERTY /scenes/0/extensions/MPEG_anchor']);
      expect(_issues(_asset(scene: <String, Object>{'anchor': -1})),
          ['INVALID_INDEX /scenes/0/extensions/MPEG_anchor/anchor']);
      expect(_issues(_asset(scene: <String, Object>{'anchor': 'a'})),
          ['TYPE_MISMATCH /scenes/0/extensions/MPEG_anchor/anchor']);
    });
  });

  group('the trackable of an anchor', () {
    test('must be an item of the trackables array', () {
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{'trackable': 1})
          ])),
          ['UNRESOLVED_REFERENCE $_root/anchors/0/trackable']);
    });

    test('is required', () {
      expect(
          _issues(_asset(anchors: <Object>[
            <String, Object>{'requiresAnchoring': true}
          ])),
          ['UNDEFINED_PROPERTY $_root/anchors/0']);
    });
  });

  group('a trackable has the properties of its type (Table 29)', () {
    const required = <int, String>{
      2: 'path',
      3: 'geometricConstraint',
      4: 'markerNode',
      5: 'markerNode',
      6: 'coordinates',
      7: 'trackableId',
    };
    final values = <String, Object>{
      'path': '/user/hand/left',
      'geometricConstraint': 1,
      'markerNode': 1,
      'coordinates': <Object>[2.35, 48.85, 35],
      'trackableId': 'id',
    };

    for (final type in required.keys) {
      test('type $type without ${required[type]} is reported', () {
        expect(
            _issues(_asset(trackables: <Object>[_trackable(type)])),
            ['MPEG_ANCHOR_TRACKABLE_MISSING_PROPERTY $_root/trackables/0']);
      });

      test('type $type with ${required[type]} is accepted', () {
        expect(
            _issues(_asset(trackables: <Object>[
              _trackable(type, <String, Object>{
                required[type]: values[required[type]]
              })
            ])),
            isEmpty);
      });
    }

    test('types without a mandatory property need none', () {
      for (final type in [0, 1]) {
        expect(_issues(_asset(trackables: <Object>[_trackable(type)])),
            isEmpty);
      }
    });

    test('a mandatory property of the wrong type is reported once', () {
      expect(
          _issues(_asset(trackables: <Object>[
            _trackable(2, <String, Object>{'path': 5})
          ])),
          ['TYPE_MISMATCH $_root/trackables/0/path']);
    });

    test('type is required and one of 0 to 7', () {
      expect(_issues(_asset(trackables: <Object>[<String, Object>{}])),
          ['UNDEFINED_PROPERTY $_root/trackables/0']);
      expect(_issues(_asset(trackables: <Object>[_trackable(8)])),
          ['VALUE_NOT_IN_LIST $_root/trackables/0/type']);
    });

    test('geometricConstraint is 0 or 1', () {
      expect(
          _issues(_asset(trackables: <Object>[
            _trackable(3, <String, Object>{'geometricConstraint': 2})
          ])),
          ['VALUE_NOT_IN_LIST $_root/trackables/0/geometricConstraint']);
    });
  });

  group('markerNode of a trackable', () {
    test('must be a node', () {
      expect(
          _issues(_asset(trackables: <Object>[
            _trackable(4, <String, Object>{'markerNode': 2})
          ])),
          ['UNRESOLVED_REFERENCE $_root/trackables/0/markerNode']);
    });

    test('marks the node as used', () {
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(trackables: <Object>[
            _trackable(5, <String, Object>{'markerNode': 1})
          ]),
          context);
      expect(gltf.nodes[1].isUsed, isTrue);
    });
  });

  group('the geolocation of a trackable (clause 8.1.2)', () {
    List<String> geo(List<Object> coordinates,
            [String name = 'coordinates']) =>
        _issues(_asset(trackables: <Object>[
          _trackable(6, <String, Object>{name: coordinates})
        ]));

    test('longitude is in -180 to 180, latitude in -90 to 90, inclusive', () {
      expect(geo(<Object>[-180, -90, 0]), isEmpty);
      expect(geo(<Object>[180, 90, -12.5]), isEmpty);
      expect(geo(<Object>[180.001, 0, 0]),
          ['VALUE_NOT_IN_RANGE $_root/trackables/0/coordinates/0']);
      expect(geo(<Object>[-181, 0, 0]),
          ['VALUE_NOT_IN_RANGE $_root/trackables/0/coordinates/0']);
      expect(geo(<Object>[0, 90.5, 0]),
          ['VALUE_NOT_IN_RANGE $_root/trackables/0/coordinates/1']);
      expect(geo(<Object>[0, -91, 0]),
          ['VALUE_NOT_IN_RANGE $_root/trackables/0/coordinates/1']);
      expect(geo(<Object>[200, 100, 0]), [
        'VALUE_NOT_IN_RANGE $_root/trackables/0/coordinates/0',
        'VALUE_NOT_IN_RANGE $_root/trackables/0/coordinates/1',
      ]);
    });

    test('the elevation is not limited', () {
      expect(geo(<Object>[0, 0, 8848]), isEmpty);
      expect(geo(<Object>[0, 0, -11000]), isEmpty);
    });

    test('three values are needed', () {
      expect(geo(<Object>[1, 2]),
          ['ARRAY_LENGTH_NOT_IN_LIST $_root/trackables/0/coordinates']);
    });

    test('the spelling of the JSON schema file is read and reported', () {
      expect(geo(<Object>[2.35, 48.85, 35], 'coordinate'),
          ['MPEG_ANCHOR_COORDINATE_SPELLING $_root/trackables/0/coordinate']);
      expect(geo(<Object>[181, 0, 0], 'coordinate'), [
        'MPEG_ANCHOR_COORDINATE_SPELLING $_root/trackables/0/coordinate',
        'VALUE_NOT_IN_RANGE $_root/trackables/0/coordinate/0',
      ]);
    });

    test('the spelling is information, not a defect', () {
      final context = Context();
      Gltf.fromMap(
          _asset(trackables: <Object>[
            _trackable(6, <String, Object>{
              'coordinate': <Object>[2.35, 48.85, 35]
            })
          ]),
          context);
      expect(context.errors, isEmpty);
      expect(context.warnings, isEmpty);
    });
  });

  group('the members of the objects', () {
    test('an anchor has the defaults of Table 28', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      final anchor = (gltf.extensions['MPEG_anchor'] as MPEGAnchor).anchors[0];
      expect(anchor.minimumRequiredSpace, [0, 0, 0]);
      expect(anchor.aligned, 0);
    });

    test('requiresAnchoring is required and a boolean', () {
      expect(
          _issues(_asset(anchors: <Object>[
            <String, Object>{'trackable': 0}
          ])),
          ['UNDEFINED_PROPERTY $_root/anchors/0']);
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{'requiresAnchoring': 1})
          ])),
          ['TYPE_MISMATCH $_root/anchors/0/requiresAnchoring']);
    });

    test('aligned is 0, 1 or 2', () {
      for (final v in [0, 1, 2]) {
        expect(
            _issues(_asset(anchors: <Object>[
              _anchor(<String, Object>{'aligned': v})
            ])),
            isEmpty);
      }
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{'aligned': 3})
          ])),
          ['VALUE_NOT_IN_LIST $_root/anchors/0/aligned']);
    });

    test('minimumRequiredSpace has three numbers', () {
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{
              'minimumRequiredSpace': <Object>[1, 2, 3]
            })
          ])),
          isEmpty);
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{
              'minimumRequiredSpace': <Object>[1, 2]
            })
          ])),
          ['ARRAY_LENGTH_NOT_IN_LIST $_root/anchors/0/minimumRequiredSpace']);
    });

    test('actions and light are indices; the arrays have no other limit', () {
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{
              'actions': <Object>[0, 0, 3],
              'light': 0,
            })
          ])),
          isEmpty);
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{'actions': <Object>[]})
          ])),
          isEmpty);
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{
              'actions': <Object>[1, -2]
            })
          ])),
          ['INVALID_INDEX $_root/anchors/0/actions/1']);
      expect(
          _issues(_asset(anchors: <Object>[
            _anchor(<String, Object>{'actions': 'a'})
          ])),
          ['TYPE_MISMATCH $_root/anchors/0/actions']);
    });

    test('an unknown member is reported at each object', () {
      expect(
          _issues(_asset(
              trackables: <Object>[
                _trackable(0, <String, Object>{'unknown': 1})
              ],
              anchors: <Object>[
                _anchor(<String, Object>{'unknown': 1})
              ],
              scene: <String, Object>{'anchor': 0, 'unknown': 1})),
          [
            'UNEXPECTED_PROPERTY /scenes/0/extensions/MPEG_anchor/unknown',
            'UNEXPECTED_PROPERTY $_root/trackables/0/unknown',
            'UNEXPECTED_PROPERTY $_root/anchors/0/unknown',
          ]);
    });

    test('empty arrays of trackables and anchors are reported', () {
      expect(_issues(_asset(trackables: <Object>[], anchors: <Object>[])), [
        'EMPTY_ENTITY $_root/trackables',
        'EMPTY_ENTITY $_root/anchors',
      ]);
    });
  });

  test('malformed values do not stop the validator', () {
    final asset = _asset(
        trackables: <Object>[
          _trackable(2, <String, Object>{'path': '/user/hand/left'}),
          _trackable(4, <String, Object>{'markerNode': 1}),
          _trackable(6, <String, Object>{
            'coordinates': <Object>[2.35, 48.85, 35]
          }),
        ],
        anchors: <Object>[
          _anchor(<String, Object>{
            'minimumRequiredSpace': <Object>[1, 1, 1],
            'aligned': 1,
            'actions': <Object>[0],
            'light': 0,
          })
        ],
        scene: <String, Object>{'anchor': 0},
        node: <String, Object>{'anchor': 0});
    expectParsesAnyValue(asset, [
      ['extensions', 'MPEG_anchor'],
      ['scenes', 0, 'extensions', 'MPEG_anchor'],
      ['nodes', 0, 'extensions', 'MPEG_anchor'],
    ]);
  });
}
