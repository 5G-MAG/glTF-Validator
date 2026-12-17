import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/ext/MPEG_audio_spatial/mpeg_audio_spatial.dart';
import 'package:test/test.dart';

import '../mpeg_fuzz.dart';

const String _root = '/extensions/MPEG_audio_spatial';
const String _node = '/nodes/0/extensions/MPEG_audio_spatial';

Map<String, Object> _source([Map<String, Object> more]) => <String, Object>{
      'id': 0,
      'type': 'Object',
      'targetSampleRate': 48000,
      'accessors': <Object>[0],
      ...?more
    };

Map<String, Object> _reverb([Map<String, Object> more]) => <String, Object>{
      'id': 0,
      'properties': <Object>[
        <String, Object>{'frequency': 1000, 'RT60': 0.8, 'DSR': -12}
      ],
      ...?more
    };

/// A file that has the MPEG_audio_spatial extension at the glTF file level
/// ([root], with reverbs unless it is given), on a scene, a camera and a node.
Map<String, Object> _asset(
    {Map<String, Object> root,
    Map<String, Object> scene,
    Map<String, Object> camera,
    Map<String, Object> node}) {
  return <String, Object>{
    'asset': <String, Object>{'version': '2.0'},
    'extensionsUsed': <Object>['MPEG_audio_spatial'],
    'extensions': <String, Object>{
      'MPEG_audio_spatial': root ??
          <String, Object>{
            'reverbs': <Object>[_reverb()]
          }
    },
    'buffers': <Object>[
      <String, Object>{'uri': 'audio.bin', 'byteLength': 64}
    ],
    'bufferViews': <Object>[
      <String, Object>{'buffer': 0, 'byteLength': 64}
    ],
    'accessors': <Object>[
      for (var i = 0; i < 2; i++)
        <String, Object>{
          'bufferView': 0,
          'componentType': 5126,
          'count': 8,
          'type': 'SCALAR'
        }
    ],
    'cameras': <Object>[
      <String, Object>{
        'type': 'perspective',
        'perspective': <String, Object>{
          'yfov': 1.0,
          'znear': 0.1,
        },
        if (camera != null)
          'extensions': <String, Object>{'MPEG_audio_spatial': camera},
      }
    ],
    'scenes': <Object>[
      <String, Object>{
        'nodes': <Object>[0],
        if (scene != null)
          'extensions': <String, Object>{'MPEG_audio_spatial': scene},
      }
    ],
    'nodes': <Object>[
      <String, Object>{
        'camera': 0,
        'extensions': <String, Object>{
          'MPEG_audio_spatial': node ??
              <String, Object>{
                'sources': <Object>[_source()],
                'listener': <String, Object>{'id': 1},
              }
        }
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
  test('a file with the extension at every place has no issue', () {
    expect(
        _issues(_asset(
            scene: <String, Object>{
              'sources': <Object>[_source()]
            },
            camera: <String, Object>{
              'listener': <String, Object>{'id': 2}
            })),
        isEmpty);
  });

  group('on a node, sources or listener is present (clause 5.4.1.1)', () {
    test('neither is reported', () {
      expect(_issues(_asset(node: <String, Object>{})),
          ['MPEG_AUDIO_SPATIAL_NODE_WITHOUT_SOURCE_OR_LISTENER $_node']);
    });

    test('one of them is enough', () {
      expect(
          _issues(_asset(node: <String, Object>{
            'sources': <Object>[_source()]
          })),
          isEmpty);
      expect(
          _issues(_asset(node: <String, Object>{
            'listener': <String, Object>{'id': 1}
          })),
          isEmpty);
    });

    test('the singular of the sentence counts, as an unknown property', () {
      expect(
          _issues(_asset(node: <String, Object>{
            'source': <Object>[_source()]
          })),
          ['UNEXPECTED_PROPERTY $_node/source']);
    });

    test('a scene or a camera needs neither', () {
      expect(_issues(_asset(scene: <String, Object>{})), isEmpty);
      expect(_issues(_asset(camera: <String, Object>{})), isEmpty);
    });
  });

  group('at the glTF file level, reverbs is present (clause 5.4.1.1)', () {
    test('without it is reported', () {
      expect(_issues(_asset(root: <String, Object>{})),
          ['MPEG_AUDIO_SPATIAL_FILE_WITHOUT_REVERBS $_root']);
    });

    test('an empty array is reported as empty', () {
      expect(_issues(_asset(root: <String, Object>{'reverbs': <Object>[]})),
          ['EMPTY_ENTITY $_root/reverbs']);
    });

    test('the singular of the sentence counts, as an unknown property', () {
      expect(
          _issues(_asset(root: <String, Object>{
            'reverb': <Object>[_reverb()]
          })),
          ['UNEXPECTED_PROPERTY $_root/reverb']);
    });
  });

  group('reverbFeedGain has as many elements as reverbFeed (Table 14)', () {
    List<String> feed(Object reverbFeed, Object gain) =>
        _issues(_asset(node: <String, Object>{
          'sources': <Object>[
            _source(<String, Object>{
              if (reverbFeed != null) 'reverbFeed': reverbFeed,
              if (gain != null) 'reverbFeedGain': gain,
            })
          ]
        }));

    test('the same number is accepted', () {
      expect(feed(<Object>[0, 1], <Object>[-3, -6.5]), isEmpty);
      expect(feed(<Object>[], <Object>[]), isEmpty);
    });

    test('a different number is reported', () {
      expect(feed(<Object>[0, 1], <Object>[-3]),
          ['MPEG_AUDIO_SPATIAL_REVERB_FEED_GAIN_LENGTH $_node/sources/0/reverbFeedGain']);
      expect(feed(<Object>[0], <Object>[-3, -6]),
          ['MPEG_AUDIO_SPATIAL_REVERB_FEED_GAIN_LENGTH $_node/sources/0/reverbFeedGain']);
    });

    test('one array alone is not compared', () {
      expect(feed(<Object>[0, 1], null), isEmpty);
      expect(feed(null, <Object>[-3]), isEmpty);
    });
  });

  group('clusterProperties is defined when isCluster is true (Table 14)', () {
    List<String> cluster(Map<String, Object> more) =>
        _issues(_asset(node: <String, Object>{
          'sources': <Object>[_source(more)]
        }));

    test('a cluster without properties is reported', () {
      expect(cluster(<String, Object>{'isCluster': true}),
          ['MPEG_AUDIO_SPATIAL_CLUSTER_WITHOUT_PROPERTIES $_node/sources/0']);
    });

    test('a cluster with properties, or no cluster, is accepted', () {
      expect(
          cluster(<String, Object>{
            'isCluster': true,
            'clusterProperties': <String, Object>{
              'sourceId': <Object>[1, 2],
              'radius': 2.5
            }
          }),
          isEmpty);
      expect(cluster(<String, Object>{'isCluster': false}), isEmpty);
    });

    test('the sources of a cluster are required', () {
      expect(
          cluster(<String, Object>{
            'isCluster': true,
            'clusterProperties': <String, Object>{'radius': 1}
          }),
          ['UNDEFINED_PROPERTY $_node/sources/0/clusterProperties']);
    });
  });

  group('referenceDistance is absent when the type is HOA (Table 14)', () {
    List<String> source(Map<String, Object> more) =>
        _issues(_asset(node: <String, Object>{
          'sources': <Object>[_source(more)]
        }));

    test('HOA with a referenceDistance is reported', () {
      expect(source(<String, Object>{'type': 'HOA', 'referenceDistance': 2}),
          ['MPEG_AUDIO_SPATIAL_HOA_REFERENCE_DISTANCE $_node/sources/0/referenceDistance']);
    });

    test('HOA without one, and Object with one, are accepted', () {
      expect(source(<String, Object>{'type': 'HOA'}), isEmpty);
      expect(source(<String, Object>{'referenceDistance': 2}), isEmpty);
    });
  });

  group('the members of a source (Table 14)', () {
    List<String> source(Map<String, Object> more) =>
        _issues(_asset(node: <String, Object>{
          'sources': <Object>[_source(more)]
        }));

    test('id, type, targetSampleRate and accessors are required', () {
      for (final member in ['id', 'type', 'targetSampleRate', 'accessors']) {
        final s = _source()..remove(member);
        expect(
            _issues(_asset(node: <String, Object>{
              'sources': <Object>[s]
            })),
            ['UNDEFINED_PROPERTY $_node/sources/0'],
            reason: 'without $member');
      }
    });

    test('type is Object or HOA', () {
      expect(source(<String, Object>{'type': 'Channel'}),
          ['VALUE_NOT_IN_LIST $_node/sources/0/type']);
    });

    test('playbackSpeed is between 0.5 and 2.0', () {
      expect(source(<String, Object>{'playbackSpeed': 0.5}), isEmpty);
      expect(source(<String, Object>{'playbackSpeed': 2}), isEmpty);
      expect(source(<String, Object>{'playbackSpeed': 0.49}),
          ['VALUE_NOT_IN_RANGE $_node/sources/0/playbackSpeed']);
      expect(source(<String, Object>{'playbackSpeed': 2.01}),
          ['VALUE_NOT_IN_RANGE $_node/sources/0/playbackSpeed']);
    });

    test('attenuation is one of the five functions', () {
      for (final f in [
        'noAttenuation',
        'inverseDistance',
        'linearDistance',
        'exponentialDistance',
        'custom'
      ]) {
        expect(source(<String, Object>{'attenuation': f}), isEmpty);
      }
      expect(source(<String, Object>{'attenuation': 'cubic'}),
          ['VALUE_NOT_IN_LIST $_node/sources/0/attenuation']);
    });

    test('the limits that only the schema files state are not applied', () {
      expect(
          source(<String, Object>{'pregain': -6, 'referenceDistance': 0.5}),
          isEmpty);
    });

    test('attenuationParameters are numbers', () {
      expect(
          source(<String, Object>{
            'attenuationParameters': <Object>[1, 0.5]
          }),
          isEmpty);
      expect(
          source(<String, Object>{
            'attenuationParameters': <Object>['a']
          }),
          ['ARRAY_TYPE_MISMATCH $_node/sources/0/attenuationParameters']);
    });

    test('the defaults of Table 14 are read', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      final audio = gltf.nodes[0].extensions['MPEG_audio_spatial']
          as MPEGAudioSpatial;
      final s = audio.sources[0];
      expect(s.pregain, 0);
      expect(s.playbackSpeed, 1);
      expect(s.attenuation, 'linearDistance');
      expect(s.referenceDistance, 1);
      expect(s.isCluster, isFalse);
    });

    test('an unknown member is reported', () {
      expect(source(<String, Object>{'unknown': 1}),
          ['UNEXPECTED_PROPERTY $_node/sources/0/unknown']);
    });
  });

  group('the accessors of a source (Table 14)', () {
    List<String> source(Object accessors) =>
        _issues(_asset(node: <String, Object>{
          'sources': <Object>[_source(<String, Object>{'accessors': accessors})]
        }));

    test('must be items of the accessors array', () {
      expect(source(<Object>[0, 1]), isEmpty);
      expect(source(<Object>[0, 2]),
          ['UNRESOLVED_REFERENCE $_node/sources/0/accessors/1']);
    });

    test('are marked as used', () {
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      expect(gltf.accessors[0].isUsed, isTrue);
      expect(gltf.accessors[1].isUsed, isFalse);
    });

    test('are at least one', () {
      expect(source(<Object>[]), ['EMPTY_ENTITY $_node/sources/0/accessors']);
    });
  });

  group('the objects of Tables 15 to 18', () {
    List<String> root(Map<String, Object> reverb) =>
        _issues(_asset(root: <String, Object>{
          'reverbs': <Object>[reverb]
        }));

    test('a reverb needs an id and properties', () {
      expect(root(<String, Object>{'id': 0}),
          ['UNDEFINED_PROPERTY $_root/reverbs/0']);
      expect(
          root(<String, Object>{'properties': _reverb()['properties']}),
          ['UNDEFINED_PROPERTY $_root/reverbs/0']);
    });

    test('bypass and predelay are read, with their defaults', () {
      expect(root(_reverb(<String, Object>{'bypass': false, 'predelay': 0.03})),
          isEmpty);
      final context = Context();
      final gltf = Gltf.fromMap(_asset(), context);
      final r = (gltf.extensions['MPEG_audio_spatial'] as MPEGAudioSpatial)
          .reverbs[0];
      expect(r.bypass, isTrue);
      expect(r.predelay, 0);
    });

    test('a reverb property needs frequency, RT60 and DSR', () {
      for (final member in ['frequency', 'RT60', 'DSR']) {
        final p = <String, Object>{'frequency': 1000, 'RT60': 0.8, 'DSR': -12}
          ..remove(member);
        expect(
            root(_reverb(<String, Object>{
              'properties': <Object>[p]
            })),
            ['UNDEFINED_PROPERTY $_root/reverbs/0/properties/0'],
            reason: 'without $member');
      }
    });

    test('a listener needs an id', () {
      expect(
          _issues(_asset(node: <String, Object>{
            'listener': <String, Object>{}
          })),
          ['UNDEFINED_PROPERTY $_node/listener']);
    });

    test('the identifiers are integers', () {
      expect(
          _issues(_asset(node: <String, Object>{
            'listener': <String, Object>{'id': 1.5}
          })),
          ['TYPE_MISMATCH $_node/listener/id']);
    });
  });

  test('malformed values do not stop the validator', () {
    final asset = _asset(
        root: <String, Object>{
          'reverbs': <Object>[_reverb(<String, Object>{'bypass': false})]
        },
        node: <String, Object>{
          'sources': <Object>[
            _source(<String, Object>{
              'pregain': 1,
              'playbackSpeed': 1.5,
              'attenuation': 'custom',
              'attenuationParameters': <Object>[1.0],
              'referenceDistance': 2,
              'reverbFeed': <Object>[0],
              'reverbFeedGain': <Object>[-3],
              'isCluster': true,
              'clusterProperties': <String, Object>{
                'sourceId': <Object>[1],
                'radius': 1
              },
            })
          ],
          'listener': <String, Object>{'id': 1},
        });
    expectParsesAnyValue(asset, [
      ['extensions', 'MPEG_audio_spatial'],
      ['nodes', 0, 'extensions', 'MPEG_audio_spatial'],
    ]);
  });
}
