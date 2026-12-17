// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 8.1 (MPEG_anchor) and
// the JSON schemas of https://github.com/MPEGGroup/Scene-Description
// (MPEG_anchor.*.schema.json, BSD-3-Clause, (c) ISO/IEC).
library gltf.extensions.mpeg_anchor;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';

const String MPEG_ANCHOR_TRACKABLES = 'trackables';
const String MPEG_ANCHOR_ANCHORS = 'anchors';
const String MPEG_ANCHOR_TRACKABLE = 'trackable';
const String MPEG_ANCHOR_REQUIRES_ANCHORING = 'requiresAnchoring';
const String MPEG_ANCHOR_MINIMUM_REQUIRED_SPACE = 'minimumRequiredSpace';
const String MPEG_ANCHOR_ALIGNED = 'aligned';
const String MPEG_ANCHOR_ACTIONS = 'actions';
const String MPEG_ANCHOR_LIGHT = 'light';
const String MPEG_ANCHOR_ANCHOR = 'anchor';
const String MPEG_ANCHOR_PATH = 'path';
const String MPEG_ANCHOR_GEOMETRIC_CONSTRAINT = 'geometricConstraint';
const String MPEG_ANCHOR_MARKER_NODE = 'markerNode';
const String MPEG_ANCHOR_COORDINATES = 'coordinates';
const String MPEG_ANCHOR_COORDINATE = 'coordinate';
const String MPEG_ANCHOR_TRACKABLE_ID = 'trackableId';

const List<String> MPEG_ANCHOR_GLTF_MEMBERS = <String>[
  MPEG_ANCHOR_TRACKABLES,
  MPEG_ANCHOR_ANCHORS
];

const List<String> MPEG_ANCHOR_ANCHOR_MEMBERS = <String>[
  MPEG_ANCHOR_TRACKABLE,
  MPEG_ANCHOR_REQUIRES_ANCHORING,
  MPEG_ANCHOR_MINIMUM_REQUIRED_SPACE,
  MPEG_ANCHOR_ALIGNED,
  MPEG_ANCHOR_ACTIONS,
  MPEG_ANCHOR_LIGHT
];

// The property of a MARKER_GEO trackable is named coordinates in the text of
// the specification and in the README of the MPEG repository, and coordinate
// in its JSON schema file: both spellings are read.
const List<String> MPEG_ANCHOR_TRACKABLE_MEMBERS = <String>[
  TYPE,
  MPEG_ANCHOR_PATH,
  MPEG_ANCHOR_GEOMETRIC_CONSTRAINT,
  MPEG_ANCHOR_MARKER_NODE,
  MPEG_ANCHOR_COORDINATES,
  MPEG_ANCHOR_COORDINATE,
  MPEG_ANCHOR_TRACKABLE_ID
];

const int TRACKABLE_FLOOR = 0;
const int TRACKABLE_VIEWER = 1;
const int TRACKABLE_CONTROLLER = 2;
const int TRACKABLE_PLANE = 3;
const int TRACKABLE_MARKER_2D = 4;
const int TRACKABLE_MARKER_3D = 5;
const int TRACKABLE_MARKER_GEO = 6;
const int TRACKABLE_APPLICATION = 7;

const List<int> MPEG_ANCHOR_TRACKABLE_TYPES = <int>[
  TRACKABLE_FLOOR,
  TRACKABLE_VIEWER,
  TRACKABLE_CONTROLLER,
  TRACKABLE_PLANE,
  TRACKABLE_MARKER_2D,
  TRACKABLE_MARKER_3D,
  TRACKABLE_MARKER_GEO,
  TRACKABLE_APPLICATION
];

const List<int> MPEG_ANCHOR_ALIGNED_VALUES = <int>[0, 1, 2];

const Extension mpegAnchorExtension =
    Extension('MPEG_anchor', <Type, ExtensionDescriptor>{
  Gltf: ExtensionDescriptor(MPEGAnchor.fromMap),
  Scene: ExtensionDescriptor(MPEGAnchorSceneReference.fromMap),
  Node: ExtensionDescriptor(MPEGAnchorNodeReference.fromMap)
});

/// The trackables and anchors, defined at the glTF file level.
class MPEGAnchor extends GltfProperty {
  final SafeList<MPEGAnchorTrackable> trackables;
  final SafeList<MPEGAnchorAnchor> anchors;

  MPEGAnchor._(this.trackables, this.anchors, Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGAnchor fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_ANCHOR_GLTF_MEMBERS, context);
    }

    final trackables = _readList<MPEGAnchorTrackable>(
        map, MPEG_ANCHOR_TRACKABLES, context, MPEGAnchorTrackable.fromMap);
    final anchors = _readList<MPEGAnchorAnchor>(
        map, MPEG_ANCHOR_ANCHORS, context, MPEGAnchorAnchor.fromMap);

    return MPEGAnchor._(trackables, anchors,
        getExtensions(map, MPEGAnchor, context), getExtras(map, context));
  }

  static SafeList<T> _readList<T>(Map<String, Object> map, String name,
      Context context, FromMapFunction<T> fromMap) {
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
    context.path.add(MPEG_ANCHOR_TRACKABLES);
    trackables.forEachWithIndices((i, trackable) {
      context.path.add(i.toString());
      trackable.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();

    context.path.add(MPEG_ANCHOR_ANCHORS);
    anchors.forEachWithIndices((i, anchor) {
      context.path.add(i.toString());
      anchor.resolveTrackable(this, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGAnchorTrackable extends GltfProperty {
  final int type;
  final String path;
  final int geometricConstraint;
  final int markerNodeIndex;
  final List<double> coordinates;
  final String trackableId;

  MPEGAnchorTrackable._(
      this.type,
      this.path,
      this.geometricConstraint,
      this.markerNodeIndex,
      this.coordinates,
      this.trackableId,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGAnchorTrackable fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_ANCHOR_TRACKABLE_MEMBERS, context);
    }

    final type = getUint(map, TYPE, context,
        req: true, list: MPEG_ANCHOR_TRACKABLE_TYPES);
    final path = getString(map, MPEG_ANCHOR_PATH, context);
    final geometricConstraint = getUint(
        map, MPEG_ANCHOR_GEOMETRIC_CONSTRAINT, context,
        list: const <int>[0, 1]);
    final markerNode =
        getIndex(map, MPEG_ANCHOR_MARKER_NODE, context, req: false);
    final trackableId = getString(map, MPEG_ANCHOR_TRACKABLE_ID, context);

    // longitude, latitude and elevation of the geolocation of the trackable
    var coordinatesName = MPEG_ANCHOR_COORDINATES;
    if (!map.containsKey(MPEG_ANCHOR_COORDINATES) &&
        map.containsKey(MPEG_ANCHOR_COORDINATE)) {
      coordinatesName = MPEG_ANCHOR_COORDINATE;
      if (context.validate) {
        context.addIssue(SemanticError.mpegAnchorCoordinateSpelling,
            name: MPEG_ANCHOR_COORDINATE);
      }
    }
    final coordinates = getFloatList(map, coordinatesName, context,
        lengthsList: const <int>[3]);
    if (context.validate && coordinates != null) {
      context.path.add(coordinatesName);
      if (coordinates[0] < -180.0 || coordinates[0] > 180.0) {
        context.addIssue(SchemaError.valueNotInRange,
            index: 0, args: [coordinates[0]]);
      }
      if (coordinates[1] < -90.0 || coordinates[1] > 90.0) {
        context.addIssue(SchemaError.valueNotInRange,
            index: 1, args: [coordinates[1]]);
      }
      context.path.removeLast();
    }

    if (context.validate) {
      String required;
      switch (type) {
        case TRACKABLE_CONTROLLER:
          required = path == null ? MPEG_ANCHOR_PATH : null;
          break;
        case TRACKABLE_PLANE:
          required = geometricConstraint == -1
              ? MPEG_ANCHOR_GEOMETRIC_CONSTRAINT
              : null;
          break;
        case TRACKABLE_MARKER_2D:
        case TRACKABLE_MARKER_3D:
          required = markerNode == -1 ? MPEG_ANCHOR_MARKER_NODE : null;
          break;
        case TRACKABLE_MARKER_GEO:
          required = coordinates == null ? MPEG_ANCHOR_COORDINATES : null;
          break;
        case TRACKABLE_APPLICATION:
          required = trackableId == null ? MPEG_ANCHOR_TRACKABLE_ID : null;
          break;
      }
      if (required != null && !_isPresent(map, required)) {
        context.addIssue(SemanticError.mpegAnchorTrackableMissingProperty,
            args: [type, required]);
      }
    }

    return MPEGAnchorTrackable._(
        type,
        path,
        geometricConstraint,
        markerNode,
        coordinates,
        trackableId,
        getExtensions(map, MPEGAnchorTrackable, context),
        getExtras(map, context));
  }

  // A present property of the wrong type has been reported already.
  static bool _isPresent(Map<String, Object> map, String name) =>
      map.containsKey(name) ||
      (name == MPEG_ANCHOR_COORDINATES &&
          map.containsKey(MPEG_ANCHOR_COORDINATE));

  Node _markerNode;
  Node get markerNode => _markerNode;

  @override
  void link(Gltf gltf, Context context) {
    if (markerNodeIndex == -1) {
      return;
    }
    _markerNode = gltf.nodes[markerNodeIndex];
    if (context.validate) {
      if (_markerNode == null) {
        context.addIssue(LinkError.unresolvedReference,
            name: MPEG_ANCHOR_MARKER_NODE, args: [markerNodeIndex]);
      } else {
        _markerNode.markAsUsed();
      }
    }
  }
}

class MPEGAnchorAnchor extends GltfProperty {
  final int trackableIndex;
  final bool requiresAnchoring;
  final List<double> minimumRequiredSpace;
  final int aligned;
  final List<int> actions;
  final int light;

  MPEGAnchorAnchor._(
      this.trackableIndex,
      this.requiresAnchoring,
      this.minimumRequiredSpace,
      this.aligned,
      this.actions,
      this.light,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGAnchorAnchor fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_ANCHOR_ANCHOR_MEMBERS, context);
    }

    return MPEGAnchorAnchor._(
        getIndex(map, MPEG_ANCHOR_TRACKABLE, context),
        getBool(map, MPEG_ANCHOR_REQUIRES_ANCHORING, context, req: true),
        getFloatList(map, MPEG_ANCHOR_MINIMUM_REQUIRED_SPACE, context,
            lengthsList: const <int>[3], def: const <double>[0, 0, 0]),
        getUint(map, MPEG_ANCHOR_ALIGNED, context,
            def: 0, list: MPEG_ANCHOR_ALIGNED_VALUES),
        getIndexList(map, MPEG_ANCHOR_ACTIONS, context),
        getIndex(map, MPEG_ANCHOR_LIGHT, context, req: false),
        getExtensions(map, MPEGAnchorAnchor, context),
        getExtras(map, context));
  }

  MPEGAnchorTrackable _trackable;
  MPEGAnchorTrackable get trackable => _trackable;

  void resolveTrackable(MPEGAnchor root, Context context) {
    if (trackableIndex == -1) {
      return;
    }
    _trackable = root.trackables[trackableIndex];
    if (context.validate && _trackable == null) {
      context.addIssue(LinkError.unresolvedReference,
          name: MPEG_ANCHOR_TRACKABLE, args: [trackableIndex]);
    }
  }
}

/// The reference to an anchor of the glTF file level extension, from a scene
/// or from a node.
abstract class MPEGAnchorReference extends GltfProperty {
  final int anchorIndex;

  MPEGAnchorReference(this.anchorIndex, Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  MPEGAnchorAnchor _anchor;
  MPEGAnchorAnchor get anchor => _anchor;

  /// Whether the other kind of reference is present in the file.
  bool _otherLevelPresent(Gltf gltf);

  @override
  void link(Gltf gltf, Context context) {
    final root = gltf.extensions[mpegAnchorExtension.name];
    if (root is MPEGAnchor) {
      if (anchorIndex != -1) {
        _anchor = root.anchors[anchorIndex];
        if (context.validate && _anchor == null) {
          context.addIssue(LinkError.unresolvedReference,
              name: MPEG_ANCHOR_ANCHOR, args: [anchorIndex]);
        }
      }
    } else if (context.validate) {
      context.addIssue(SchemaError.unsatisfiedDependency,
          args: ['/$EXTENSIONS/${mpegAnchorExtension.name}']);
    }

    if (context.validate && _otherLevelPresent(gltf)) {
      context.addIssue(LinkError.mpegAnchorSceneAndNode);
    }
  }
}

class MPEGAnchorSceneReference extends MPEGAnchorReference {
  MPEGAnchorSceneReference._(
      int anchorIndex, Map<String, Object> extensions, Object extras)
      : super(anchorIndex, extensions, extras);

  static MPEGAnchorSceneReference fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, const <String>[MPEG_ANCHOR_ANCHOR], context);
    }
    return MPEGAnchorSceneReference._(
        getIndex(map, MPEG_ANCHOR_ANCHOR, context),
        getExtensions(map, MPEGAnchorSceneReference, context),
        getExtras(map, context));
  }

  @override
  bool _otherLevelPresent(Gltf gltf) =>
      gltf.nodes.any(
          (n) => n != null && n.extensions.containsKey(mpegAnchorExtension.name));
}

class MPEGAnchorNodeReference extends MPEGAnchorReference {
  MPEGAnchorNodeReference._(
      int anchorIndex, Map<String, Object> extensions, Object extras)
      : super(anchorIndex, extensions, extras);

  static MPEGAnchorNodeReference fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, const <String>[MPEG_ANCHOR_ANCHOR], context);
    }
    return MPEGAnchorNodeReference._(
        getIndex(map, MPEG_ANCHOR_ANCHOR, context),
        getExtensions(map, MPEGAnchorNodeReference, context),
        getExtras(map, context));
  }

  @override
  bool _otherLevelPresent(Gltf gltf) => gltf.scenes.any(
      (s) => s != null && s.extensions.containsKey(mpegAnchorExtension.name));
}
