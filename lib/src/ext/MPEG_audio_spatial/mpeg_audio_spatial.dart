// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 5.4.1
// (MPEG_audio_spatial, Tables 13 to 18). The PDF governs this extension: the
// files of the MPEG repository (MPEG_audio_spatial.*.schema.json, BSD-3-Clause,
// (c) ISO/IEC) are older than the PDF, so a limit that only the schema files
// state (pregain and referenceDistance minimums) is not applied.
library gltf.extensions.mpeg_audio_spatial;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';

const String AUDIO_SOURCES = 'sources';
const String AUDIO_LISTENER = 'listener';
const String AUDIO_REVERBS = 'reverbs';
const String AUDIO_ID = 'id';
const String AUDIO_TARGET_SAMPLE_RATE = 'targetSampleRate';
const String AUDIO_PREGAIN = 'pregain';
const String AUDIO_PLAYBACK_SPEED = 'playbackSpeed';
const String AUDIO_ATTENUATION = 'attenuation';
const String AUDIO_ATTENUATION_PARAMETERS = 'attenuationParameters';
const String AUDIO_REFERENCE_DISTANCE = 'referenceDistance';
const String AUDIO_ACCESSORS = 'accessors';
const String AUDIO_REVERB_FEED = 'reverbFeed';
const String AUDIO_REVERB_FEED_GAIN = 'reverbFeedGain';
const String AUDIO_IS_CLUSTER = 'isCluster';
const String AUDIO_CLUSTER_PROPERTIES = 'clusterProperties';
const String AUDIO_SOURCE_ID = 'sourceId';
const String AUDIO_RADIUS = 'radius';
const String AUDIO_BYPASS = 'bypass';
const String AUDIO_PROPERTIES = 'properties';
const String AUDIO_PREDELAY = 'predelay';
const String AUDIO_FREQUENCY = 'frequency';
const String AUDIO_RT60 = 'RT60';
const String AUDIO_DSR = 'DSR';

const String AUDIO_TYPE_OBJECT = 'Object';
const String AUDIO_TYPE_HOA = 'HOA';

const List<String> MPEG_AUDIO_SPATIAL_MEMBERS = <String>[
  AUDIO_SOURCES,
  AUDIO_LISTENER,
  AUDIO_REVERBS
];

const List<String> MPEG_AUDIO_SPATIAL_SOURCE_TYPES = <String>[
  AUDIO_TYPE_OBJECT,
  AUDIO_TYPE_HOA
];

const List<String> MPEG_AUDIO_SPATIAL_ATTENUATIONS = <String>[
  'noAttenuation',
  'inverseDistance',
  'linearDistance',
  'exponentialDistance',
  'custom'
];

const List<String> MPEG_AUDIO_SPATIAL_SOURCE_MEMBERS = <String>[
  AUDIO_ID,
  TYPE,
  AUDIO_TARGET_SAMPLE_RATE,
  AUDIO_PREGAIN,
  AUDIO_PLAYBACK_SPEED,
  AUDIO_ATTENUATION,
  AUDIO_ATTENUATION_PARAMETERS,
  AUDIO_REFERENCE_DISTANCE,
  AUDIO_ACCESSORS,
  AUDIO_REVERB_FEED,
  AUDIO_REVERB_FEED_GAIN,
  AUDIO_IS_CLUSTER,
  AUDIO_CLUSTER_PROPERTIES
];

const List<String> MPEG_AUDIO_SPATIAL_CLUSTER_MEMBERS = <String>[
  AUDIO_SOURCE_ID,
  AUDIO_RADIUS
];

const List<String> MPEG_AUDIO_SPATIAL_LISTENER_MEMBERS = <String>[AUDIO_ID];

const List<String> MPEG_AUDIO_SPATIAL_REVERB_MEMBERS = <String>[
  AUDIO_ID,
  AUDIO_BYPASS,
  AUDIO_PROPERTIES,
  AUDIO_PREDELAY
];

const List<String> MPEG_AUDIO_SPATIAL_REVERB_PROPERTY_MEMBERS = <String>[
  AUDIO_FREQUENCY,
  AUDIO_RT60,
  AUDIO_DSR
];

const Extension mpegAudioSpatialExtension =
    Extension('MPEG_audio_spatial', <Type, ExtensionDescriptor>{
  Gltf: ExtensionDescriptor(MPEGAudioSpatial.fromGltfMap),
  Scene: ExtensionDescriptor(MPEGAudioSpatial.fromSceneMap),
  Camera: ExtensionDescriptor(MPEGAudioSpatial.fromCameraMap),
  Node: ExtensionDescriptor(MPEGAudioSpatial.fromNodeMap)
});

enum MPEGAudioSpatialLevel { gltf, scene, camera, node }

class MPEGAudioSpatial extends GltfProperty {
  final MPEGAudioSpatialLevel level;
  final SafeList<MPEGAudioSpatialSource> sources;
  final MPEGAudioSpatialListener listener;
  final SafeList<MPEGAudioSpatialReverb> reverbs;

  MPEGAudioSpatial._(this.level, this.sources, this.listener, this.reverbs,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGAudioSpatial fromGltfMap(Map<String, Object> map, Context context) =>
      _fromMap(map, context, MPEGAudioSpatialLevel.gltf);

  static MPEGAudioSpatial fromSceneMap(
          Map<String, Object> map, Context context) =>
      _fromMap(map, context, MPEGAudioSpatialLevel.scene);

  static MPEGAudioSpatial fromCameraMap(
          Map<String, Object> map, Context context) =>
      _fromMap(map, context, MPEGAudioSpatialLevel.camera);

  static MPEGAudioSpatial fromNodeMap(Map<String, Object> map, Context context) =>
      _fromMap(map, context, MPEGAudioSpatialLevel.node);

  static MPEGAudioSpatial _fromMap(
      Map<String, Object> map, Context context, MPEGAudioSpatialLevel level) {
    if (context.validate) {
      checkMembers(map, MPEG_AUDIO_SPATIAL_MEMBERS, context);
    }

    final sources = _readList<MPEGAudioSpatialSource>(
        map, AUDIO_SOURCES, context, MPEGAudioSpatialSource.fromMap);
    final listener = getObjectFromInnerMap(
        map, AUDIO_LISTENER, context, MPEGAudioSpatialListener.fromMap);
    final reverbs = _readList<MPEGAudioSpatialReverb>(
        map, AUDIO_REVERBS, context, MPEGAudioSpatialReverb.fromMap);

    if (context.validate) {
      // Clause 5.4.1.1: the sentences say the source and reverb properties,
      // Table 13 names them sources and reverbs; both spellings count here.
      if (level == MPEGAudioSpatialLevel.node &&
          !map.containsKey(AUDIO_SOURCES) &&
          !map.containsKey('source') &&
          !map.containsKey(AUDIO_LISTENER)) {
        context.addIssue(SemanticError.mpegAudioSpatialNodeWithoutSourceOrListener);
      }
      if (level == MPEGAudioSpatialLevel.gltf &&
          !map.containsKey(AUDIO_REVERBS) &&
          !map.containsKey('reverb')) {
        context.addIssue(SemanticError.mpegAudioSpatialFileWithoutReverbs);
      }
    }

    return MPEGAudioSpatial._(
        level,
        sources,
        listener,
        reverbs,
        getExtensions(map, MPEGAudioSpatial, context),
        getExtras(map, context));
  }

  static SafeList<T> _readList<T>(Map<String, Object> map, String name,
      Context context, FromMapFunction<T> fromMap) {
    if (!map.containsKey(name)) {
      return SafeList<T>.empty(name);
    }
    final maps = getMapList(map, name, context);
    if (maps == null) {
      return SafeList<T>.empty(name);
    }
    final list = SafeList<T>(maps.length, name);
    context.path.add(name);
    for (var i = 0; i < maps.length; i++) {
      context.path.add(i.toString());
      list[i] = fromMap(maps[i], context);
      context.path.removeLast();
    }
    context.path.removeLast();
    return list;
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(AUDIO_SOURCES);
    sources.forEachWithIndices((i, source) {
      context.path.add(i.toString());
      source.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGAudioSpatialSource extends GltfProperty {
  final int id;
  final String type;
  final double targetSampleRate;
  final double pregain;
  final double playbackSpeed;
  final String attenuation;
  final List<double> attenuationParameters;
  final double referenceDistance;
  final List<int> accessorIndices;
  final List<int> reverbFeed;
  final List<double> reverbFeedGain;
  final bool isCluster;
  final MPEGAudioSpatialClusterProperties clusterProperties;

  MPEGAudioSpatialSource._(
      this.id,
      this.type,
      this.targetSampleRate,
      this.pregain,
      this.playbackSpeed,
      this.attenuation,
      this.attenuationParameters,
      this.referenceDistance,
      this.accessorIndices,
      this.reverbFeed,
      this.reverbFeedGain,
      this.isCluster,
      this.clusterProperties,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGAudioSpatialSource fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_AUDIO_SPATIAL_SOURCE_MEMBERS, context);
    }

    final id = getInteger(map, AUDIO_ID, context, req: true);
    final type = getString(map, TYPE, context,
        req: true, list: MPEG_AUDIO_SPATIAL_SOURCE_TYPES);
    final targetSampleRate =
        getFloat(map, AUDIO_TARGET_SAMPLE_RATE, context, req: true);
    final pregain = getFloat(map, AUDIO_PREGAIN, context, def: 0);
    // Table 14: the value shall be between 0.5 and 2.0
    final playbackSpeed =
        getFloat(map, AUDIO_PLAYBACK_SPEED, context, def: 1, min: 0.5, max: 2);
    final attenuation = getString(map, AUDIO_ATTENUATION, context,
        def: 'linearDistance', list: MPEG_AUDIO_SPATIAL_ATTENUATIONS);
    final attenuationParameters =
        getFloatList(map, AUDIO_ATTENUATION_PARAMETERS, context);
    final referenceDistance =
        getFloat(map, AUDIO_REFERENCE_DISTANCE, context, def: 1);
    final accessors = _requiredIndexList(map, AUDIO_ACCESSORS, context);
    final reverbFeed = getIndexList(map, AUDIO_REVERB_FEED, context);
    final reverbFeedGain = _floatList(map, AUDIO_REVERB_FEED_GAIN, context);
    final isCluster = getBool(map, AUDIO_IS_CLUSTER, context);
    final clusterProperties = getObjectFromInnerMap(
        map,
        AUDIO_CLUSTER_PROPERTIES,
        context,
        MPEGAudioSpatialClusterProperties.fromMap);

    if (context.validate) {
      if (reverbFeed != null &&
          reverbFeedGain != null &&
          reverbFeed.length != reverbFeedGain.length) {
        context.addIssue(SemanticError.mpegAudioSpatialReverbFeedGainLength,
            name: AUDIO_REVERB_FEED_GAIN,
            args: [reverbFeedGain.length, reverbFeed.length]);
      }
      if (isCluster && !map.containsKey(AUDIO_CLUSTER_PROPERTIES)) {
        context.addIssue(SemanticError.mpegAudioSpatialClusterWithoutProperties);
      }
      if (type == AUDIO_TYPE_HOA && map.containsKey(AUDIO_REFERENCE_DISTANCE)) {
        context.addIssue(SemanticError.mpegAudioSpatialHoaReferenceDistance,
            name: AUDIO_REFERENCE_DISTANCE);
      }
    }

    return MPEGAudioSpatialSource._(
        id,
        type,
        targetSampleRate,
        pregain,
        playbackSpeed,
        attenuation,
        attenuationParameters,
        referenceDistance,
        accessors,
        reverbFeed,
        reverbFeedGain,
        isCluster,
        clusterProperties,
        getExtensions(map, MPEGAudioSpatialSource, context),
        getExtras(map, context));
  }

  // An array that is mandatory and has at least one item (the JSON schema
  // file states minItems 1).
  static List<int> _requiredIndexList(
      Map<String, Object> map, String name, Context context) {
    if (!map.containsKey(name)) {
      context.addIssue(SchemaError.undefinedProperty, args: [name]);
      return null;
    }
    final list = getIndexList(map, name, context);
    if (list != null && list.isEmpty) {
      context.addIssue(SchemaError.emptyEntity, name: name);
    }
    return list;
  }

  // An array of numbers of any length: the core reader rejects an empty array.
  static List<double> _floatList(
      Map<String, Object> map, String name, Context context) {
    final value = map[name];
    if (value is List<Object> && value.isEmpty) {
      return <double>[];
    }
    return getFloatList(map, name, context);
  }

  final List<Accessor> accessors = <Accessor>[];

  void link(Gltf gltf, Context context) {
    if (accessorIndices == null) {
      return;
    }
    context.path.add(AUDIO_ACCESSORS);
    for (var i = 0; i < accessorIndices.length; i++) {
      final index = accessorIndices[i];
      if (index == -1) {
        continue;
      }
      final accessor = gltf.accessors[index];
      if (accessor == null) {
        if (context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              index: i, args: [index]);
        }
      } else {
        accessor.markAsUsed();
        accessors.add(accessor);
      }
    }
    context.path.removeLast();
  }
}

class MPEGAudioSpatialClusterProperties extends GltfProperty {
  final List<int> sourceIds;
  final double radius;

  MPEGAudioSpatialClusterProperties._(this.sourceIds, this.radius,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGAudioSpatialClusterProperties fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_AUDIO_SPATIAL_CLUSTER_MEMBERS, context);
    }
    return MPEGAudioSpatialClusterProperties._(
        _sourceIds(map, context),
        getFloat(map, AUDIO_RADIUS, context, def: 0),
        getExtensions(map, MPEGAudioSpatialClusterProperties, context),
        getExtras(map, context));
  }

  // Table 18: an array of integers, the unique identifiers of the sources.
  static List<int> _sourceIds(Map<String, Object> map, Context context) {
    if (!map.containsKey(AUDIO_SOURCE_ID)) {
      context.addIssue(SchemaError.undefinedProperty, args: [AUDIO_SOURCE_ID]);
      return null;
    }
    return getIndexList(map, AUDIO_SOURCE_ID, context);
  }
}

class MPEGAudioSpatialListener extends GltfProperty {
  final int id;

  MPEGAudioSpatialListener._(
      this.id, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGAudioSpatialListener fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_AUDIO_SPATIAL_LISTENER_MEMBERS, context);
    }
    return MPEGAudioSpatialListener._(
        getInteger(map, AUDIO_ID, context, req: true),
        getExtensions(map, MPEGAudioSpatialListener, context),
        getExtras(map, context));
  }
}

class MPEGAudioSpatialReverb extends GltfProperty {
  final int id;
  final bool bypass;
  final SafeList<MPEGAudioSpatialReverbProperty> properties;
  final double predelay;

  MPEGAudioSpatialReverb._(this.id, this.bypass, this.properties,
      this.predelay, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGAudioSpatialReverb fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_AUDIO_SPATIAL_REVERB_MEMBERS, context);
    }

    final id = getInteger(map, AUDIO_ID, context, req: true);
    final bypass = getBool(map, AUDIO_BYPASS, context, def: true);
    final propertyMaps = getMapList(map, AUDIO_PROPERTIES, context);
    SafeList<MPEGAudioSpatialReverbProperty> properties;
    if (propertyMaps != null) {
      properties = SafeList<MPEGAudioSpatialReverbProperty>(
          propertyMaps.length, AUDIO_PROPERTIES);
      context.path.add(AUDIO_PROPERTIES);
      for (var i = 0; i < propertyMaps.length; i++) {
        context.path.add(i.toString());
        properties[i] =
            MPEGAudioSpatialReverbProperty.fromMap(propertyMaps[i], context);
        context.path.removeLast();
      }
      context.path.removeLast();
    } else {
      properties = SafeList<MPEGAudioSpatialReverbProperty>.empty(
          AUDIO_PROPERTIES);
    }
    final predelay = getFloat(map, AUDIO_PREDELAY, context, def: 0);

    return MPEGAudioSpatialReverb._(
        id,
        bypass,
        properties,
        predelay,
        getExtensions(map, MPEGAudioSpatialReverb, context),
        getExtras(map, context));
  }
}

class MPEGAudioSpatialReverbProperty extends GltfProperty {
  final double frequency;
  final double rt60;
  final double dsr;

  MPEGAudioSpatialReverbProperty._(this.frequency, this.rt60, this.dsr,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGAudioSpatialReverbProperty fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_AUDIO_SPATIAL_REVERB_PROPERTY_MEMBERS, context);
    }
    return MPEGAudioSpatialReverbProperty._(
        getFloat(map, AUDIO_FREQUENCY, context, req: true),
        getFloat(map, AUDIO_RT60, context, req: true),
        getFloat(map, AUDIO_DSR, context, req: true),
        getExtensions(map, MPEGAudioSpatialReverbProperty, context),
        getExtras(map, context));
  }
}
