import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/ext/MPEG_interactivity/mpeg_interactivity.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _ext = '/scenes/0/extensions/MPEG_scene_interactivity';
const String _nodeExt = '/nodes/0/extensions/MPEG_node_interactivity';

Map<String, Object> _trigger([Map<String, Object> more]) => <String, Object>{
      'type': 0,
      'nodes': <Object>[0],
      ...?more,
    };

Map<String, Object> _action([Map<String, Object> more]) => <String, Object>{
      'type': 2,
      'nodes': <Object>[0],
      ...?more,
    };

Map<String, Object> _behavior([Map<String, Object> more]) => <String, Object>{
      'triggers': <Object>[0],
      'actions': <Object>[0],
      'triggersCombinationControl': '#0',
      'triggersActivationControl': 0,
      'actionsControl': 0,
      ...?more,
    };

/// A file with three nodes (the third is not in the scene), one material, one
/// media, and the scene extension built from [triggers], [actions] and [behaviors].
Map<String, Object> _asset(
    {List<Object> triggers,
    List<Object> actions,
    List<Object> behaviors,
    Map<String, Object> sceneMore,
    bool media = true,
    bool onNode = false}) {
  final extension = <String, Object>{
    'triggers': triggers ?? <Object>[_trigger()],
    'actions': actions ?? <Object>[_action()],
    'behaviors': behaviors ?? <Object>[_behavior()],
    ...?sceneMore,
  };
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>[
      'MPEG_scene_interactivity',
      if (media) 'MPEG_media',
    ],
    if (media)
      'extensions': <String, Object>{
        'MPEG_media': <String, Object>{
          'media': <Object>[
            <String, Object>{
              'alternatives': <Object>[
                <String, Object>{'uri': 'a.mp4', 'mimeType': 'video/mp4'}
              ]
            }
          ]
        }
      },
    'materials': <Object>[<String, Object>{}],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0, 1],
        if (!onNode)
          'extensions': <String, Object>{'MPEG_scene_interactivity': extension},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'name': 'a',
        if (onNode)
          'extensions': <String, Object>{'MPEG_scene_interactivity': extension},
      },
      <String, Object>{'name': 'b'},
      <String, Object>{'name': 'c'},
    ],
  };
}

/// A file whose node 0 has MPEG_node_interactivity with these triggers.
Map<String, Object> _nodeAsset(List<Object> triggers,
    {bool onScene = false}) {
  final extension = <String, Object>{'triggers': triggers};
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_node_interactivity'],
    'meshes': <Object>[
      <String, Object>{
        'primitives': <Object>[
          <String, Object>{
            'attributes': <String, Object>{'POSITION': 0}
          }
        ]
      }
    ],
    'accessors': <Object>[
      <String, Object>{
        'bufferView': 0,
        'componentType': 5126,
        'count': 3,
        'type': 'VEC3',
        'min': <Object>[0, 0, 0],
        'max': <Object>[1, 1, 1],
      }
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 36, 'target': 34962}
    ],
    'buffers': <Object>[
      <String, Object>{'uri': 'a.bin', 'byteLength': 36}
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0, 1],
        if (onScene)
          'extensions': <String, Object>{'MPEG_node_interactivity': extension},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'mesh': 0,
        if (!onScene)
          'extensions': <String, Object>{'MPEG_node_interactivity': extension},
      },
      <String, Object>{'name': 'b'},
    ],
  };
}

// Core observations on the minimal file, not about the extension.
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
  test('a scene with a trigger, an action and a behavior has no issue', () {
    expect(_issues(_asset()), isEmpty);
  });

  group('a behavior refers to triggers and actions of the scene', () {
    test('that exist', () {
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{
              'triggers': <Object>[0, 0],
              'actions': <Object>[0]
            })
          ])),
          isEmpty);
    });

    test('a trigger that does not exist is reported', () {
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{
              'triggers': <Object>[0, 3]
            })
          ])),
          ['UNRESOLVED_REFERENCE $_ext/behaviors/0/triggers/1']);
    });

    test('an action that does not exist is reported', () {
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{
              'actions': <Object>[2]
            })
          ])),
          ['UNRESOLVED_REFERENCE $_ext/behaviors/0/actions/0']);
    });

    test('the interrupting action must exist', () {
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{'interruptAction': 0})
          ])),
          isEmpty);
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{'interruptAction': 5})
          ])),
          ['UNRESOLVED_REFERENCE $_ext/behaviors/0/interruptAction']);
    });
  });

  group('the nodes of a trigger or an action exist', () {
    test('a node that does not exist is reported', () {
      expect(
          _issues(_asset(
              triggers: <Object>[
                _trigger(<String, Object>{
                  'nodes': <Object>[0, 3]
                })
              ],
              actions: <Object>[
                _action(<String, Object>{
                  'nodes': <Object>[5]
                })
              ])),
          [
            'UNRESOLVED_REFERENCE $_ext/triggers/0/nodes/1',
            'UNRESOLVED_REFERENCE $_ext/actions/0/nodes/0',
          ]);
    });

    test('the reference node and the camera node exist', () {
      expect(
          _issues(_asset(triggers: <Object>[
            _trigger(<String, Object>{'referenceNode': 1}),
            _trigger(<String, Object>{
              'type': 3,
              'cameraNode': 1,
            }),
          ])),
          isEmpty);
      expect(
          _issues(_asset(triggers: <Object>[
            _trigger(<String, Object>{'referenceNode': 4}),
          ])),
          ['UNRESOLVED_REFERENCE $_ext/triggers/0/referenceNode']);
    });

    test('the nodes are marked as used', () {
      final context = Context();
      final gltf = Gltf.fromMap(
          _asset(triggers: <Object>[
            _trigger(<String, Object>{
              'nodes': <Object>[2]
            })
          ]),
          context);
      expect(gltf.nodes[2].isUsed, isTrue);
      final other = Gltf.fromMap(_asset(), Context());
      expect(other.nodes[2].isUsed, isFalse);
    });
  });

  group('a user input description is an OpenXR path name string', () {
    const valid = [
      '/user/hand/left/grip',
      '/user/hand/left/aim/pose',
      '/user/hand.left/a-b_c.d',
      '/a',
      '/0',
    ];
    const invalid = [
      '',
      '/',
      'user/hand/left',
      '/user/hand/',
      '/user//hand',
      '/User/hand',
      '/user/hand left',
      '/user/./hand',
      '/user/../hand',
      '/user/hand/.',
      '/user/hand/..',
      '//user',
      '/user/hand#1',
    ];

    test('isOpenXrPathName', () {
      for (final path in valid) {
        expect(isOpenXrPathName(path), isTrue, reason: path);
      }
      for (final path in invalid) {
        expect(isOpenXrPathName(path), isFalse, reason: path);
      }
    });

    test('in a user input trigger', () {
      for (final path in valid) {
        expect(
            _issues(_asset(triggers: <Object>[
              <String, Object>{'type': 2, 'userInputDescription': path}
            ])),
            isEmpty,
            reason: path);
      }
      for (final path in invalid) {
        expect(
            _issues(_asset(triggers: <Object>[
              <String, Object>{'type': 2, 'userInputDescription': path}
            ])),
            ['MPEG_INTERACTIVITY_USER_INPUT_PATH $_ext/triggers/0/userInputDescription'],
            reason: path);
      }
    });

    test('in a manipulate action', () {
      Map<String, Object> manipulate(String path) => _action(<String, Object>{
            'type': 5,
            'manipulateActionType': 0,
            'userInputDescription': path,
          });
      expect(_issues(_asset(actions: <Object>[manipulate('/user/hand/left/aim')])),
          isEmpty);
      expect(_issues(_asset(actions: <Object>[manipulate('left hand')])),
          ['MPEG_INTERACTIVITY_USER_INPUT_PATH $_ext/actions/0/userInputDescription']);
    });
  });

  group('the properties a trigger of each type must have', () {
    final complete = <int, Map<String, Object>>{
      0: <String, Object>{
        'nodes': <Object>[0]
      },
      1: <String, Object>{
        'nodes': <Object>[0],
        'distanceUpperLimit': 2.5
      },
      2: <String, Object>{'userInputDescription': '/user/hand/left/grip'},
      3: <String, Object>{
        'cameraNode': 1,
        'nodes': <Object>[0]
      },
    };

    for (final type in complete.keys) {
      test('type $type: complete is accepted, each property is required', () {
        Map<String, Object> make(Map<String, Object> m) =>
            <String, Object>{'type': type, ...m};
        expect(_issues(_asset(triggers: <Object>[make(complete[type])])),
            isEmpty);
        for (final name in complete[type].keys) {
          final m = <String, Object>{...complete[type]}..remove(name);
          expect(_issues(_asset(triggers: <Object>[make(m)])),
              ['MPEG_INTERACTIVITY_MISSING_PROPERTY $_ext/triggers/0'],
              reason: 'type $type without $name');
        }
      });
    }

    test('the type is required and one of 0 to 3', () {
      expect(_issues(_asset(triggers: <Object>[<String, Object>{}])),
          ['UNDEFINED_PROPERTY $_ext/triggers/0']);
      expect(
          _issues(_asset(triggers: <Object>[
            <String, Object>{'type': 4}
          ])),
          ['VALUE_NOT_IN_LIST $_ext/triggers/0/type']);
    });
  });

  group('the properties a primitive of each type must have', () {
    final complete = <int, Map<String, Object>>{
      0: <String, Object>{
        'width': 1,
        'height': 1,
        'length': 1,
        'centroid': <Object>[0, 0, 0]
      },
      1: <String, Object>{
        'width': 1,
        'height': 1,
        'centroid': <Object>[0, 0]
      },
      2: <String, Object>{
        'radius': 1,
        'length': 1,
        'centroid': <Object>[0, 0, 0]
      },
      3: <String, Object>{
        'radius': 1,
        'baseCentroid': <Object>[0, 0, 0],
        'topCentroid': <Object>[0, 1, 0]
      },
      4: <String, Object>{
        'radius': 1,
        'centroid': <Object>[0, 0, 0]
      },
    };

    List<String> primitive(Map<String, Object> p) =>
        _issues(_asset(triggers: <Object>[
          _trigger(<String, Object>{
            'primitives': <Object>[p]
          })
        ]));

    for (final type in complete.keys) {
      test('type $type: complete is accepted, each property is required', () {
        expect(primitive(<String, Object>{'type': type, ...complete[type]}),
            isEmpty);
        for (final name in complete[type].keys) {
          final m = <String, Object>{'type': type, ...complete[type]}
            ..remove(name);
          expect(primitive(m),
              ['MPEG_INTERACTIVITY_MISSING_PROPERTY $_ext/triggers/0/primitives/0'],
              reason: 'type $type without $name');
        }
      });
    }

    test('the type defaults to 0, so the properties of type 0 are required', () {
      expect(primitive(<String, Object>{}), hasLength(4));
    });

    test('the lengths of the arrays', () {
      expect(
          primitive(<String, Object>{
            'type': 4,
            'radius': 1,
            'centroid': <Object>[0, 0, 0, 0]
          }),
          ['ARRAY_LENGTH_NOT_IN_LIST $_ext/triggers/0/primitives/0/centroid']);
      expect(
          primitive(<String, Object>{
            'type': 4,
            'radius': 1,
            'centroid': <Object>[0, 0],
            'transformationMatrix': List<Object>.filled(17, 1)
          }),
          [
            'ARRAY_LENGTH_NOT_IN_LIST $_ext/triggers/0/primitives/0/transformationMatrix'
          ]);
    });
  });

  group('the properties an action of each type must have', () {
    final complete = <int, Map<String, Object>>{
      0: <String, Object>{
        'activationStatus': 1,
        'nodes': <Object>[0]
      },
      1: <String, Object>{
        'transform': List<Object>.filled(16, 0),
        'nodes': <Object>[0]
      },
      2: <String, Object>{
        'nodes': <Object>[0]
      },
      4: <String, Object>{'media': 0, 'mediaControl': 0},
      5: <String, Object>{
        'manipulateActionType': 0,
        'userInputDescription': '/user/hand/left/grip',
        'nodes': <Object>[0]
      },
      6: <String, Object>{
        'material': 0,
        'nodes': <Object>[0]
      },
      7: <String, Object>{
        'hapticActionNodes': <Object>[
          <String, Object>{
            'node': 0,
            'haptic_action_medias': <Object>[<String, Object>{}]
          }
        ]
      },
    };

    for (final type in complete.keys) {
      test('type $type: complete is accepted, each property is required', () {
        Map<String, Object> make(Map<String, Object> m) =>
            <String, Object>{'type': type, ...m};
        expect(_issues(_asset(actions: <Object>[make(complete[type])])),
            isEmpty);
        for (final name in complete[type].keys) {
          final m = <String, Object>{...complete[type]}..remove(name);
          expect(_issues(_asset(actions: <Object>[make(m)])),
              ['MPEG_INTERACTIVITY_MISSING_PROPERTY $_ext/actions/0'],
              reason: 'type $type without $name');
        }
      });
    }

    test('type 3 needs the animation and the control', () {
      expect(
          _issues(_asset(actions: <Object>[
            <String, Object>{'type': 3, 'animationControl': 1}
          ])),
          [
            'MPEG_INTERACTIVITY_MISSING_PROPERTY $_ext/actions/0',
          ]);
      expect(
          _issues(_asset(actions: <Object>[
            <String, Object>{'type': 3, 'animation': 0, 'animationControl': 1}
          ])),
          ['UNRESOLVED_REFERENCE $_ext/actions/0/animation']);
    });

    final urns = <String, List<String>>{
      'social': ['authorised', 'nodes'],
      'restricted': ['permissionId', 'nodes'],
      'parental': ['age', 'descriptors', 'nodes'],
      'speech': ['nodes'],
      'capabilities': ['capabilities', 'nodes'],
      'disabilities': ['disabilities', 'nodes'],
    };
    final values = <String, Object>{
      'authorised': <Object>['a'],
      'permissionId': 'p',
      'age': 12,
      'descriptors': <Object>['d'],
      'capabilities': <Object>['c'],
      'disabilities': <Object>['x'],
      'nodes': <Object>[0],
    };

    for (final urn in urns.keys) {
      test('an avatar action $urn has ${urns[urn]}', () {
        Map<String, Object> make(Iterable<String> names) => <String, Object>{
              'type': 8,
              'avatarAction': 'urn:mpeg:sd:2023:avatar:actionslist/$urn',
              for (final n in names) n: values[n],
            };
        expect(_issues(_asset(actions: <Object>[make(urns[urn])])), isEmpty);
        for (final name in urns[urn]) {
          expect(
              _issues(_asset(actions: <Object>[
                make(urns[urn].where((n) => n != name))
              ])),
              ['MPEG_INTERACTIVITY_MISSING_PROPERTY $_ext/actions/0'],
              reason: 'without $name');
        }
      });
    }

    test('an avatar action needs avatarAction', () {
      expect(
          _issues(_asset(actions: <Object>[
            <String, Object>{'type': 8}
          ])),
          ['MPEG_INTERACTIVITY_MISSING_PROPERTY $_ext/actions/0']);
    });

    test('the type is required and one of 0 to 8', () {
      expect(_issues(_asset(actions: <Object>[<String, Object>{}])),
          ['UNDEFINED_PROPERTY $_ext/actions/0']);
      expect(
          _issues(_asset(actions: <Object>[
            <String, Object>{'type': 9}
          ])),
          ['VALUE_NOT_IN_LIST $_ext/actions/0/type']);
    });
  });

  group('the references of an action', () {
    test('a media must be an item of MPEG_media', () {
      Map<String, Object> media(int i) =>
          <String, Object>{'type': 4, 'media': i, 'mediaControl': 0};
      expect(_issues(_asset(actions: <Object>[media(0)])), isEmpty);
      expect(_issues(_asset(actions: <Object>[media(1)])),
          ['UNRESOLVED_REFERENCE $_ext/actions/0/media']);
      expect(_issues(_asset(actions: <Object>[media(0)], media: false)), [
        'UNSATISFIED_DEPENDENCY $_ext/actions/0',
      ]);
    });

    test('a material must be an item of the materials', () {
      Map<String, Object> material(int i) => _action(
          <String, Object>{'type': 6, 'material': i});
      expect(_issues(_asset(actions: <Object>[material(0)])), isEmpty);
      expect(_issues(_asset(actions: <Object>[material(3)])),
          ['UNRESOLVED_REFERENCE $_ext/actions/0/material']);
    });

    test('the node of a haptic action must exist', () {
      expect(
          _issues(_asset(actions: <Object>[
            <String, Object>{
              'type': 7,
              'hapticActionNodes': <Object>[
                <String, Object>{
                  'node': 6,
                  'haptic_action_medias': <Object>[<String, Object>{}]
                }
              ]
            }
          ])),
          ['UNRESOLVED_REFERENCE $_ext/actions/0/hapticActionNodes/0/node']);
    });
  });

  group('the enumerations, patterns and lengths', () {
    test('behavior controls', () {
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{
              'triggersActivationControl': 6,
              'actionsControl': 2
            })
          ])),
          [
            'VALUE_NOT_IN_LIST $_ext/behaviors/0/triggersActivationControl',
            'VALUE_NOT_IN_LIST $_ext/behaviors/0/actionsControl',
          ]);
    });

    test('the combination of the triggers is a logical expression', () {
      for (final good in ['#0', '(#0|#1)&(~#2|#3)', '~#1', '#1&#2']) {
        expect(
            _issues(_asset(behaviors: <Object>[
              _behavior(<String, Object>{'triggersCombinationControl': good})
            ])),
            isEmpty,
            reason: good);
      }
      expect(
          _issues(_asset(behaviors: <Object>[
            _behavior(<String, Object>{'triggersCombinationControl': 'abc'})
          ])),
          ['PATTERN_MISMATCH $_ext/behaviors/0/triggersCombinationControl']);
    });

    test('the members of a behavior are required', () {
      for (final name in [
        'triggers',
        'actions',
        'triggersCombinationControl',
        'triggersActivationControl',
        'actionsControl'
      ]) {
        final b = _behavior()..remove(name);
        expect(_issues(_asset(behaviors: <Object>[b])),
            ['UNDEFINED_PROPERTY $_ext/behaviors/0'],
            reason: 'without $name');
      }
    });

    test('action members', () {
      expect(
          _issues(_asset(actions: <Object>[
            _action(<String, Object>{'activationStatus': 2})
          ])),
          ['VALUE_NOT_IN_LIST $_ext/actions/0/activationStatus']);
      expect(
          _issues(_asset(actions: <Object>[
            _action(<String, Object>{
              'type': 1,
              'transform': List<Object>.filled(15, 0)
            })
          ])),
          ['ARRAY_LENGTH_NOT_IN_LIST $_ext/actions/0/transform']);
      expect(
          _issues(_asset(actions: <Object>[
            _action(<String, Object>{
              'axis': <Object>[1, 0]
            })
          ])),
          ['ARRAY_LENGTH_NOT_IN_LIST $_ext/actions/0/axis']);
    });

    test('the defaults of the scene object are read', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      final s = gltf.scenes[0].extensions['MPEG_scene_interactivity']
          as MPEGSceneInteractivity;
      expect(s.gravity, -9.81);
      expect(s.recommendedPhysicsFrameRate, 50);
      expect(s.bounceThreshold, 1);
      expect(s.recommendedPhysicsHighPrecision, isFalse);
    });

    test('triggers, actions and behaviors are required and not empty', () {
      for (final name in ['triggers', 'actions', 'behaviors']) {
        final a = _asset();
        (((a['scenes'] as List)[0] as Map)['extensions']
                as Map)['MPEG_scene_interactivity']
            .remove(name);
        expect(_issues(a), contains('UNDEFINED_PROPERTY $_ext'),
            reason: 'without $name');
      }
      expect(_issues(_asset(triggers: <Object>[])), [
        'EMPTY_ENTITY $_ext/triggers',
        'UNRESOLVED_REFERENCE $_ext/behaviors/0/triggers/0',
      ]);
    });

    test('an unknown member is reported', () {
      expect(_issues(_asset(sceneMore: <String, Object>{'unknown': 1})),
          ['UNEXPECTED_PROPERTY $_ext/unknown']);
    });
  });

  group('MPEG_node_interactivity', () {
    test('a collision, a proximity, a user input and a visibility trigger', () {
      expect(
          _issues(_nodeAsset(<Object>[
            <String, Object>{
              'type': 0,
              'collider': 0,
              'isStatic': true,
              'usePhysics': false
            },
            <String, Object>{'type': 1, 'allowOcclusion': true},
            <String, Object>{
              'type': 2,
              'userInputParameters': <Object>['max speed = 0.5']
            },
            <String, Object>{
              'type': 3,
              'allowsPartialOcclusion': false,
              'nodes': <Object>[1],
              'mesh': 0
            },
          ])),
          isEmpty);
    });

    test('each type has the properties it requires', () {
      const required = <int, List<String>>{
        0: ['collider', 'isStatic', 'usePhysics'],
        1: ['allowOcclusion'],
        2: ['userInputParameters'],
        3: ['allowsPartialOcclusion'],
      };
      final values = <String, Object>{
        'collider': 0,
        'isStatic': true,
        'usePhysics': false,
        'allowOcclusion': true,
        'userInputParameters': <Object>['a'],
        'allowsPartialOcclusion': true,
      };
      for (final type in required.keys) {
        for (final name in required[type]) {
          final t = <String, Object>{'type': type};
          for (final n in required[type]) {
            if (n != name) {
              t[n] = values[n];
            }
          }
          expect(_issues(_nodeAsset(<Object>[t])),
              ['MPEG_INTERACTIVITY_MISSING_PROPERTY $_nodeExt/triggers/0'],
              reason: 'type $type without $name');
        }
      }
    });

    test('only distinct types are allowed', () {
      expect(
          _issues(_nodeAsset(<Object>[
            <String, Object>{'type': 1, 'allowOcclusion': true},
            <String, Object>{'type': 1, 'allowOcclusion': false},
          ])),
          ['MPEG_INTERACTIVITY_DUPLICATE_TRIGGER_TYPE $_nodeExt/triggers/1/type']);
    });

    test('the collider and the mesh must be meshes', () {
      expect(
          _issues(_nodeAsset(<Object>[
            <String, Object>{
              'type': 0,
              'collider': 4,
              'isStatic': true,
              'usePhysics': false
            },
            <String, Object>{
              'type': 3,
              'allowsPartialOcclusion': true,
              'mesh': 3
            },
          ])),
          [
            'UNRESOLVED_REFERENCE $_nodeExt/triggers/0/collider',
            'UNRESOLVED_REFERENCE $_nodeExt/triggers/1/mesh',
          ]);
    });

    test('damping, restitution and friction are not negative', () {
      Map<String, Object> collision(Map<String, Object> more) =>
          <String, Object>{
            'type': 0,
            'collider': 0,
            'isStatic': true,
            'usePhysics': false,
            ...more
          };
      for (final name in [
        'linearDamping',
        'angularDamping',
        'restitution',
        'staticFriction',
        'dynamicFriction'
      ]) {
        expect(
            _issues(_nodeAsset(<Object>[
              collision(<String, Object>{name: -0.1})
            ])),
            ['VALUE_NOT_IN_RANGE $_nodeExt/triggers/0/$name'],
            reason: name);
        expect(
            _issues(_nodeAsset(<Object>[
              collision(<String, Object>{name: 0})
            ])),
            isEmpty,
            reason: name);
      }
    });

    test('triggers are required; an unknown member is reported', () {
      expect(_issues(_nodeAsset(<Object>[])), ['EMPTY_ENTITY $_nodeExt/triggers']);
      expect(
          _issues(_nodeAsset(<Object>[
            <String, Object>{
              'type': 1,
              'allowOcclusion': true,
              'unknown': 1
            }
          ])),
          ['UNEXPECTED_PROPERTY $_nodeExt/triggers/0/unknown']);
    });
  });

  group('placement', () {
    test('MPEG_scene_interactivity is only allowed on a scene', () {
      expect(_issues(_asset(onNode: true)), [
        'UNEXPECTED_EXTENSION_OBJECT /nodes/0/extensions/MPEG_scene_interactivity'
      ]);
    });

    test('MPEG_node_interactivity is only allowed on a node', () {
      expect(
          _issues(_nodeAsset(<Object>[
            <String, Object>{'type': 1, 'allowOcclusion': true}
          ], onScene: true)),
          [
            'UNEXPECTED_EXTENSION_OBJECT /scenes/0/extensions/MPEG_node_interactivity'
          ]);
    });
  });

  test('malformed values do not stop the validator', () {
    final asset = _asset(
        triggers: <Object>[
          _trigger(<String, Object>{
            'type': 1,
            'distanceUpperLimit': 3,
            'referenceNode': 1,
            'primitives': <Object>[
              <String, Object>{
                'type': 4,
                'radius': 1,
                'centroid': <Object>[0, 0, 0]
              }
            ]
          })
        ],
        actions: <Object>[
          _action(<String, Object>{
            'type': 7,
            'hapticActionNodes': <Object>[
              <String, Object>{
                'node': 0,
                'haptic_action_medias': <Object>[
                  <String, Object>{'mediaIndex': 0, 'loop': true}
                ]
              }
            ],
          }),
          _action(<String, Object>{
            'type': 8,
            'avatarAction': 'urn:mpeg:sd:2023:avatar:actionslist/social',
            'authorised': <Object>['a'],
          }),
        ],
        behaviors: <Object>[
          _behavior(<String, Object>{'interruptAction': 0, 'priority': 1})
        ],
        sceneMore: <String, Object>{'gravity': -3});
    expectParsesAnyValue(asset, [
      ['scenes', 0, 'extensions', 'MPEG_scene_interactivity'],
    ]);
    expectParsesAnyValue(
        _nodeAsset(<Object>[
          <String, Object>{
            'type': 0,
            'collider': 0,
            'isStatic': true,
            'usePhysics': true,
            'mass': 1,
            'primitives': <Object>[
              <String, Object>{
                'type': 4,
                'radius': 1,
                'centroid': <Object>[0, 0, 0]
              }
            ]
          }
        ]),
        [
          ['nodes', 0, 'extensions', 'MPEG_node_interactivity'],
        ]);
  });
}
