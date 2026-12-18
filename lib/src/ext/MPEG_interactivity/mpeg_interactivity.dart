// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 8.2
// (MPEG_scene_interactivity and MPEG_node_interactivity, Tables 32 to 48) and
// the JSON schemas of https://github.com/MPEGGroup/Scene-Description
// (MPEG_interactivity/*.schema.json, BSD-3-Clause, (c) ISO/IEC). The files of
// the MPEG repository are newer than the PDF and govern this extension.
library gltf.extensions.mpeg_interactivity;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';

const String INTERACTIVITY_TRIGGERS = 'triggers';
const String INTERACTIVITY_ACTIONS = 'actions';
const String INTERACTIVITY_BEHAVIORS = 'behaviors';
const String INTERACTIVITY_NODES = 'nodes';
const String INTERACTIVITY_USER_INPUT_DESCRIPTION = 'userInputDescription';
const String INTERACTIVITY_DISTANCE_UPPER_LIMIT = 'distanceUpperLimit';
const String INTERACTIVITY_CAMERA_NODE = 'cameraNode';
const String INTERACTIVITY_REFERENCE_NODE = 'referenceNode';
const String INTERACTIVITY_PRIMITIVES = 'primitives';
const String INTERACTIVITY_ANIMATION = 'animation';
const String INTERACTIVITY_MEDIA = 'media';
const String INTERACTIVITY_MATERIAL = 'material';
const String INTERACTIVITY_HAPTIC_ACTION_NODES = 'hapticActionNodes';
const String INTERACTIVITY_AVATAR_ACTION = 'avatarAction';

const List<String> MPEG_SCENE_INTERACTIVITY_MEMBERS = <String>[
  INTERACTIVITY_TRIGGERS,
  INTERACTIVITY_ACTIONS,
  INTERACTIVITY_BEHAVIORS,
  'recommendedPhysicsHighPrecision',
  'gravity',
  'recommendedPhysicsFrameRate',
  'bounceThreshold'
];

const List<String> MPEG_INTERACTIVITY_TRIGGER_MEMBERS = <String>[
  TYPE,
  INTERACTIVITY_USER_INPUT_DESCRIPTION,
  'distanceLowerLimit',
  INTERACTIVITY_DISTANCE_UPPER_LIMIT,
  INTERACTIVITY_REFERENCE_NODE,
  INTERACTIVITY_CAMERA_NODE,
  INTERACTIVITY_NODES,
  INTERACTIVITY_PRIMITIVES
];

const List<String> MPEG_INTERACTIVITY_PRIMITIVE_MEMBERS = <String>[
  TYPE,
  'boundary',
  'transformationMatrix',
  'width',
  'height',
  'length',
  'radius',
  'baseCentroid',
  'topCentroid',
  'centroid'
];

const List<String> MPEG_INTERACTIVITY_ACTION_MEMBERS = <String>[
  TYPE,
  'delay',
  'activationStatus',
  'transform',
  INTERACTIVITY_ANIMATION,
  'animationControl',
  INTERACTIVITY_MEDIA,
  'mediaControl',
  'axis',
  'manipulateActionType',
  INTERACTIVITY_USER_INPUT_DESCRIPTION,
  INTERACTIVITY_MATERIAL,
  INTERACTIVITY_NODES,
  INTERACTIVITY_HAPTIC_ACTION_NODES,
  INTERACTIVITY_AVATAR_ACTION,
  'authorised',
  'permissionId',
  'age',
  'descriptors',
  'microphone',
  'capabilities',
  'disabilities'
];

const List<String> MPEG_INTERACTIVITY_BEHAVIOR_MEMBERS = <String>[
  INTERACTIVITY_TRIGGERS,
  INTERACTIVITY_ACTIONS,
  'triggersCombinationControl',
  'triggersActivationControl',
  'actionsControl',
  'interruptAction',
  'priority'
];

const List<String> MPEG_INTERACTIVITY_HAPTIC_ACTION_NODE_MEMBERS = <String>[
  'node',
  'material_haptic_modality',
  'actionLocation',
  'washout',
  'useCollider',
  'haptic_action_medias'
];

// The schema file of the HapticActionMedia object requires media_index and
// perception_indices and defines mediaIndex and perceptionIndices: both
// spellings are read, and none is required.
const List<String> MPEG_INTERACTIVITY_HAPTIC_ACTION_MEDIA_MEMBERS = <String>[
  'mediaIndex',
  'media_index',
  'perceptionIndices',
  'perception_indices',
  'haptic_modality',
  'haptic_control',
  'loop'
];

const List<String> MPEG_NODE_INTERACTIVITY_TRIGGER_MEMBERS = <String>[
  TYPE,
  'collider',
  'isStatic',
  'usePhysics',
  INTERACTIVITY_PRIMITIVES,
  'needPreciseCollisionDetection',
  'linearDamping',
  'angularDamping',
  'useGravity',
  'mass',
  'restitution',
  'staticFriction',
  'dynamicFriction',
  'allowOcclusion',
  'upperDistanceWeight',
  'lowerDistanceWeight',
  'userInputParameters',
  'allowsPartialOcclusion',
  INTERACTIVITY_NODES,
  'mesh'
];

const int TRIGGER_COLLISION = 0;
const int TRIGGER_PROXIMITY = 1;
const int TRIGGER_USER_INPUT = 2;
const int TRIGGER_VISIBILITY = 3;

const int ACTION_MANIPULATE = 5;
const int ACTION_SET_AVATAR = 8;

const List<int> MPEG_INTERACTIVITY_TRIGGER_TYPES = <int>[0, 1, 2, 3];
const List<int> MPEG_INTERACTIVITY_PRIMITIVE_TYPES = <int>[0, 1, 2, 3, 4];
const List<int> MPEG_INTERACTIVITY_ACTION_TYPES = <int>[
  0,
  1,
  2,
  3,
  4,
  5,
  6,
  7,
  8
];
const List<int> MPEG_INTERACTIVITY_ZERO_ONE = <int>[0, 1];
const List<int> MPEG_INTERACTIVITY_ZERO_TO_THREE = <int>[0, 1, 2, 3];
const List<int> MPEG_INTERACTIVITY_MANIPULATE_TYPES = <int>[0, 1, 2, 3, 4];
const List<int> MPEG_INTERACTIVITY_ACTIVATION_CONTROLS = <int>[
  0,
  1,
  2,
  3,
  4,
  5
];

/// The properties that a trigger of each type must have.
const Map<int, List<String>> MPEG_INTERACTIVITY_TRIGGER_REQUIRED =
    <int, List<String>>{
  0: <String>['nodes'],
  1: <String>['nodes', 'distanceUpperLimit'],
  2: <String>['userInputDescription'],
  3: <String>['cameraNode', 'nodes'],
};

/// The properties that a primitive of each type must have.
const Map<int, List<String>> MPEG_INTERACTIVITY_PRIMITIVE_REQUIRED =
    <int, List<String>>{
  0: <String>['width', 'height', 'length', 'centroid'],
  1: <String>['width', 'height', 'centroid'],
  2: <String>['radius', 'length', 'centroid'],
  3: <String>['radius', 'baseCentroid', 'topCentroid'],
  4: <String>['radius', 'centroid'],
};

/// The properties that an action of each type must have.
const Map<int, List<String>> MPEG_INTERACTIVITY_ACTION_REQUIRED =
    <int, List<String>>{
  0: <String>['activationStatus', 'nodes'],
  1: <String>['transform', 'nodes'],
  2: <String>['nodes'],
  3: <String>['animation', 'animationControl'],
  4: <String>['media', 'mediaControl'],
  5: <String>['manipulateActionType', 'userInputDescription', 'nodes'],
  6: <String>['material', 'nodes'],
  7: <String>['hapticActionNodes'],
  8: <String>['avatarAction'],
};

/// The properties that an avatar action must have, by avatarAction.
const Map<String, List<String>> MPEG_INTERACTIVITY_AVATAR_ACTION_REQUIRED =
    <String, List<String>>{
  'urn:mpeg:sd:2023:avatar:actionslist/social': <String>['authorised', 'nodes'],
  'urn:mpeg:sd:2023:avatar:actionslist/restricted': <String>[
    'permissionId',
    'nodes'
  ],
  'urn:mpeg:sd:2023:avatar:actionslist/parental': <String>[
    'age',
    'descriptors',
    'nodes'
  ],
  'urn:mpeg:sd:2023:avatar:actionslist/speech': <String>['nodes'],
  'urn:mpeg:sd:2023:avatar:actionslist/capabilities': <String>[
    'capabilities',
    'nodes'
  ],
  'urn:mpeg:sd:2023:avatar:actionslist/disabilities': <String>[
    'disabilities',
    'nodes'
  ],
};

/// The properties that a node trigger of each type must have. A collision
/// trigger with usePhysics true has more (the schema file compares usePhysics
/// with the string "true", so that rule is not applied).
const Map<int, List<String>> MPEG_NODE_INTERACTIVITY_TRIGGER_REQUIRED =
    <int, List<String>>{
  0: <String>['collider', 'isStatic', 'usePhysics'],
  1: <String>['allowOcclusion'],
  2: <String>['userInputParameters'],
  3: <String>['allowsPartialOcclusion'],
};

final RegExp _openXrCharacters = RegExp(r'^[a-z0-9_./-]+$');
final RegExp _triggersCombination = RegExp(r'([~&|]{0,2}[(]*[~]?#[0-9][)]*)+');

/// Whether [path] is a path name string of OpenXR 1.0, clause 6.2: characters
/// a-z 0-9 - _ . and /, one leading slash, no trailing slash, no two adjacent
/// slashes, no two slashes separated only by periods, and not only periods
/// after the final slash.
bool isOpenXrPathName(String path) {
  if (!_openXrCharacters.hasMatch(path) ||
      !path.startsWith('/') ||
      path.endsWith('/')) {
    return false;
  }
  return path
      .substring(1)
      .split('/')
      .every((segment) => segment.replaceAll('.', '').isNotEmpty);
}

const Extension mpegSceneInteractivityExtension =
    Extension('MPEG_scene_interactivity', <Type, ExtensionDescriptor>{
  Scene: ExtensionDescriptor(MPEGSceneInteractivity.fromMap)
});

const Extension mpegNodeInteractivityExtension =
    Extension('MPEG_node_interactivity', <Type, ExtensionDescriptor>{
  Node: ExtensionDescriptor(MPEGNodeInteractivity.fromMap)
});

/// Reports the properties of [required] that [map] does not have.
void _checkRequired(Map<String, Object> map, Context context, String kind,
    int type, Map<int, List<String>> required) {
  if (!context.validate) {
    return;
  }
  for (final name in required[type] ?? const <String>[]) {
    if (!map.containsKey(name)) {
      context.addIssue(SemanticError.mpegInteractivityMissingProperty,
          args: [kind, type, name]);
    }
  }
}

/// Reports a user input description that is not an OpenXR path name string.
void _checkUserInputDescription(String value, Context context) {
  if (context.validate && value != null && !isOpenXrPathName(value)) {
    context.addIssue(SemanticError.mpegInteractivityUserInputPath,
        name: INTERACTIVITY_USER_INPUT_DESCRIPTION, args: [value]);
  }
}

class MPEGSceneInteractivity extends GltfProperty {
  final SafeList<MPEGInteractivityTrigger> triggers;
  final SafeList<MPEGInteractivityAction> actions;
  final SafeList<MPEGInteractivityBehavior> behaviors;
  final bool recommendedPhysicsHighPrecision;
  final double gravity;
  final double recommendedPhysicsFrameRate;
  final double bounceThreshold;

  MPEGSceneInteractivity._(
      this.triggers,
      this.actions,
      this.behaviors,
      this.recommendedPhysicsHighPrecision,
      this.gravity,
      this.recommendedPhysicsFrameRate,
      this.bounceThreshold,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGSceneInteractivity fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_SCENE_INTERACTIVITY_MEMBERS, context);
    }
    return MPEGSceneInteractivity._(
        getObjectList(map, INTERACTIVITY_TRIGGERS, context,
            MPEGInteractivityTrigger.fromMap,
            req: true),
        getObjectList(map, INTERACTIVITY_ACTIONS, context,
            MPEGInteractivityAction.fromMap,
            req: true),
        getObjectList(map, INTERACTIVITY_BEHAVIORS, context,
            MPEGInteractivityBehavior.fromMap,
            req: true),
        getBool(map, 'recommendedPhysicsHighPrecision', context),
        getFloat(map, 'gravity', context, def: -9.81),
        getFloat(map, 'recommendedPhysicsFrameRate', context, def: 50),
        getFloat(map, 'bounceThreshold', context, def: 1),
        getExtensions(map, MPEGSceneInteractivity, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(INTERACTIVITY_TRIGGERS);
    triggers.forEachWithIndices((i, trigger) {
      context.path.add(i.toString());
      trigger.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();

    context.path.add(INTERACTIVITY_ACTIONS);
    actions.forEachWithIndices((i, action) {
      context.path.add(i.toString());
      action.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();

    context.path.add(INTERACTIVITY_BEHAVIORS);
    behaviors.forEachWithIndices((i, behavior) {
      context.path.add(i.toString());
      behavior.resolve(this, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGInteractivityPrimitive extends GltfProperty {
  final int type;
  final double boundary;
  final List<double> transformationMatrix;
  final double width;
  final double height;
  final double length;
  final double radius;
  final List<double> baseCentroid;
  final List<double> topCentroid;
  final List<double> centroid;

  MPEGInteractivityPrimitive._(
      this.type,
      this.boundary,
      this.transformationMatrix,
      this.width,
      this.height,
      this.length,
      this.radius,
      this.baseCentroid,
      this.topCentroid,
      this.centroid,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGInteractivityPrimitive fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_INTERACTIVITY_PRIMITIVE_MEMBERS, context);
    }
    const upToThree = <int>[1, 2, 3];
    final type = getUint(map, TYPE, context,
        def: 0, list: MPEG_INTERACTIVITY_PRIMITIVE_TYPES);
    _checkRequired(map, context, 'primitive', type,
        MPEG_INTERACTIVITY_PRIMITIVE_REQUIRED);
    return MPEGInteractivityPrimitive._(
        type,
        getFloat(map, 'boundary', context, def: 0),
        getFloatList(map, 'transformationMatrix', context,
            lengthsList: List<int>.generate(16, (i) => i + 1)),
        getFloat(map, 'width', context),
        getFloat(map, 'height', context),
        getFloat(map, 'length', context),
        getFloat(map, 'radius', context),
        getFloatList(map, 'baseCentroid', context, lengthsList: upToThree),
        getFloatList(map, 'topCentroid', context, lengthsList: upToThree),
        getFloatList(map, 'centroid', context, lengthsList: upToThree),
        getExtensions(map, MPEGInteractivityPrimitive, context),
        getExtras(map, context));
  }
}

class MPEGInteractivityTrigger extends GltfProperty {
  final int type;
  final String userInputDescription;
  final double distanceLowerLimit;
  final double distanceUpperLimit;
  final int referenceNodeIndex;
  final int cameraNodeIndex;
  final List<int> nodeIndices;
  final SafeList<MPEGInteractivityPrimitive> primitives;

  MPEGInteractivityTrigger._(
      this.type,
      this.userInputDescription,
      this.distanceLowerLimit,
      this.distanceUpperLimit,
      this.referenceNodeIndex,
      this.cameraNodeIndex,
      this.nodeIndices,
      this.primitives,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGInteractivityTrigger fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_INTERACTIVITY_TRIGGER_MEMBERS, context);
    }
    final type = getUint(map, TYPE, context,
        req: true, list: MPEG_INTERACTIVITY_TRIGGER_TYPES);
    _checkRequired(
        map, context, 'trigger', type, MPEG_INTERACTIVITY_TRIGGER_REQUIRED);
    final userInputDescription =
        getString(map, INTERACTIVITY_USER_INPUT_DESCRIPTION, context);
    _checkUserInputDescription(userInputDescription, context);
    return MPEGInteractivityTrigger._(
        type,
        userInputDescription,
        getFloat(map, 'distanceLowerLimit', context, def: 0),
        getFloat(map, INTERACTIVITY_DISTANCE_UPPER_LIMIT, context),
        getIndex(map, INTERACTIVITY_REFERENCE_NODE, context, req: false),
        getIndex(map, INTERACTIVITY_CAMERA_NODE, context, req: false),
        getIndexList(map, INTERACTIVITY_NODES, context, nonEmpty: true),
        getObjectList(map, INTERACTIVITY_PRIMITIVES, context,
            MPEGInteractivityPrimitive.fromMap),
        getExtensions(map, MPEGInteractivityTrigger, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    resolveNodes(gltf, context, nodeIndices, INTERACTIVITY_NODES);
    _resolveNode(gltf, context, referenceNodeIndex, INTERACTIVITY_REFERENCE_NODE);
    _resolveNode(gltf, context, cameraNodeIndex, INTERACTIVITY_CAMERA_NODE);
  }
}

void _resolveNode(Gltf gltf, Context context, int index, String name) {
  if (index == -1) {
    return;
  }
  final node = gltf.nodes[index];
  if (node == null) {
    if (context.validate) {
      context.addIssue(LinkError.unresolvedReference,
          name: name, args: [index]);
    }
  } else {
    node.markAsUsed();
  }
}

class MPEGInteractivityAction extends GltfProperty {
  final int type;
  final double delay;
  final int activationStatus;
  final List<double> transform;
  final int animationIndex;
  final int animationControl;
  final int mediaIndex;
  final int mediaControl;
  final List<double> axis;
  final int manipulateActionType;
  final String userInputDescription;
  final int materialIndex;
  final List<int> nodeIndices;
  final SafeList<MPEGInteractivityHapticActionNode> hapticActionNodes;
  final String avatarAction;

  MPEGInteractivityAction._(
      this.type,
      this.delay,
      this.activationStatus,
      this.transform,
      this.animationIndex,
      this.animationControl,
      this.mediaIndex,
      this.mediaControl,
      this.axis,
      this.manipulateActionType,
      this.userInputDescription,
      this.materialIndex,
      this.nodeIndices,
      this.hapticActionNodes,
      this.avatarAction,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGInteractivityAction fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_INTERACTIVITY_ACTION_MEMBERS, context);
    }
    final type = getUint(map, TYPE, context,
        req: true, list: MPEG_INTERACTIVITY_ACTION_TYPES);
    _checkRequired(
        map, context, 'action', type, MPEG_INTERACTIVITY_ACTION_REQUIRED);

    final activationStatus = getUint(map, 'activationStatus', context,
        list: MPEG_INTERACTIVITY_ZERO_ONE);
    final transform = getFloatList(map, 'transform', context,
        lengthsList: const <int>[16]);
    final animationControl = getUint(map, 'animationControl', context,
        list: MPEG_INTERACTIVITY_ZERO_TO_THREE);
    final mediaControl = getUint(map, 'mediaControl', context,
        list: MPEG_INTERACTIVITY_ZERO_TO_THREE);
    final axis = getFloatList(map, 'axis', context,
        lengthsList: const <int>[3], def: const <double>[0, 1, 0]);
    final manipulateActionType = getUint(map, 'manipulateActionType', context,
        list: MPEG_INTERACTIVITY_MANIPULATE_TYPES);
    final userInputDescription =
        getString(map, INTERACTIVITY_USER_INPUT_DESCRIPTION, context);
    if (type == ACTION_MANIPULATE) {
      _checkUserInputDescription(userInputDescription, context);
    }
    final avatarAction = getString(map, INTERACTIVITY_AVATAR_ACTION, context);
    if (type == ACTION_SET_AVATAR) {
      for (final name
          in MPEG_INTERACTIVITY_AVATAR_ACTION_REQUIRED[avatarAction] ??
              const <String>[]) {
        if (context.validate && !map.containsKey(name)) {
          context.addIssue(SemanticError.mpegInteractivityMissingProperty,
              args: ['avatar action ' + avatarAction, type, name]);
        }
      }
    }
    // The properties of the avatar actions, read for their types.
    getStringArray(map, 'authorised', context);
    getString(map, 'permissionId', context);
    getUint(map, 'age', context);
    getStringArray(map, 'descriptors', context);
    getBool(map, 'microphone', context);
    getStringArray(map, 'capabilities', context);
    getStringArray(map, 'disabilities', context);

    return MPEGInteractivityAction._(
        type,
        getFloat(map, 'delay', context, def: 0),
        activationStatus,
        transform,
        getIndex(map, INTERACTIVITY_ANIMATION, context, req: false),
        animationControl,
        getIndex(map, INTERACTIVITY_MEDIA, context, req: false),
        mediaControl,
        axis,
        manipulateActionType,
        userInputDescription,
        getIndex(map, INTERACTIVITY_MATERIAL, context, req: false),
        getIndexList(map, INTERACTIVITY_NODES, context, nonEmpty: true),
        getObjectList(map, INTERACTIVITY_HAPTIC_ACTION_NODES, context,
            MPEGInteractivityHapticActionNode.fromMap),
        avatarAction,
        getExtensions(map, MPEGInteractivityAction, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    resolveNodes(gltf, context, nodeIndices, INTERACTIVITY_NODES);

    if (animationIndex != -1) {
      final animation = gltf.animations[animationIndex];
      if (animation == null) {
        if (context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              name: INTERACTIVITY_ANIMATION, args: [animationIndex]);
        }
      } else {
        animation.markAsUsed();
      }
    }

    if (materialIndex != -1) {
      final material = gltf.materials[materialIndex];
      if (material == null) {
        if (context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              name: INTERACTIVITY_MATERIAL, args: [materialIndex]);
        }
      } else {
        material.markAsUsed();
      }
    }

    if (mediaIndex != -1 && context.validate) {
      final mediaObject = gltf.extensions['MPEG_media'];
      if (mediaObject is MPEGMediaObject) {
        if (mediaObject.media[mediaIndex] == null) {
          context.addIssue(LinkError.unresolvedReference,
              name: INTERACTIVITY_MEDIA, args: [mediaIndex]);
        }
      } else {
        context.addIssue(SchemaError.unsatisfiedDependency,
            args: ['/$EXTENSIONS/MPEG_media']);
      }
    }

    context.path.add(INTERACTIVITY_HAPTIC_ACTION_NODES);
    hapticActionNodes.forEachWithIndices((i, haptic) {
      context.path.add(i.toString());
      haptic.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGInteractivityHapticActionNode extends GltfProperty {
  final int nodeIndex;
  final SafeList<MPEGInteractivityHapticActionMedia> hapticActionMedias;

  MPEGInteractivityHapticActionNode._(this.nodeIndex, this.hapticActionMedias,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGInteractivityHapticActionNode fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_INTERACTIVITY_HAPTIC_ACTION_NODE_MEMBERS, context);
    }
    final node = getIndex(map, 'node', context);
    final medias = getObjectList(map, 'haptic_action_medias', context,
        MPEGInteractivityHapticActionMedia.fromMap,
        req: true);
    // The modalities and the location are read for their types.
    getIndexList(map, 'material_haptic_modality', context);
    getUint(map, 'actionLocation', context);
    getBool(map, 'washout', context);
    getBool(map, 'useCollider', context);
    return MPEGInteractivityHapticActionNode._(
        node,
        medias,
        getExtensions(map, MPEGInteractivityHapticActionNode, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    _resolveNode(gltf, context, nodeIndex, 'node');
  }
}

class MPEGInteractivityHapticActionMedia extends GltfProperty {
  MPEGInteractivityHapticActionMedia._(
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGInteractivityHapticActionMedia fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(
          map, MPEG_INTERACTIVITY_HAPTIC_ACTION_MEDIA_MEMBERS, context);
    }
    for (final name in const ['mediaIndex', 'media_index']) {
      getIndex(map, name, context, req: false);
    }
    for (final name in const ['perceptionIndices', 'perception_indices']) {
      getIndexList(map, name, context);
    }
    getIndexList(map, 'haptic_modality', context);
    getUint(map, 'haptic_control', context, list: MPEG_INTERACTIVITY_ZERO_TO_THREE);
    getBool(map, 'loop', context);
    return MPEGInteractivityHapticActionMedia._(
        getExtensions(map, MPEGInteractivityHapticActionMedia, context),
        getExtras(map, context));
  }
}

class MPEGInteractivityBehavior extends GltfProperty {
  final List<int> triggerIndices;
  final List<int> actionIndices;
  final String triggersCombinationControl;
  final int triggersActivationControl;
  final int actionsControl;
  final int interruptAction;
  final double priority;

  MPEGInteractivityBehavior._(
      this.triggerIndices,
      this.actionIndices,
      this.triggersCombinationControl,
      this.triggersActivationControl,
      this.actionsControl,
      this.interruptAction,
      this.priority,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGInteractivityBehavior fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_INTERACTIVITY_BEHAVIOR_MEMBERS, context);
    }
    return MPEGInteractivityBehavior._(
        getIndexList(map, INTERACTIVITY_TRIGGERS, context,
            req: true, nonEmpty: true),
        getIndexList(map, INTERACTIVITY_ACTIONS, context,
            req: true, nonEmpty: true),
        getString(map, 'triggersCombinationControl', context,
            req: true, regexp: _triggersCombination),
        getUint(map, 'triggersActivationControl', context,
            req: true, list: MPEG_INTERACTIVITY_ACTIVATION_CONTROLS),
        getUint(map, 'actionsControl', context,
            req: true, list: MPEG_INTERACTIVITY_ZERO_ONE),
        getIndex(map, 'interruptAction', context, req: false),
        getFloat(map, 'priority', context, def: 0),
        getExtensions(map, MPEGInteractivityBehavior, context),
        getExtras(map, context));
  }

  /// Resolves the triggers and actions against those of the scene.
  void resolve(MPEGSceneInteractivity scene, Context context) {
    if (!context.validate) {
      return;
    }
    _resolveAll(context, triggerIndices, scene.triggers, INTERACTIVITY_TRIGGERS);
    _resolveAll(context, actionIndices, scene.actions, INTERACTIVITY_ACTIONS);
    if (interruptAction != -1 && scene.actions[interruptAction] == null) {
      context.addIssue(LinkError.unresolvedReference,
          name: 'interruptAction', args: [interruptAction]);
    }
  }

  static void _resolveAll(Context context, List<int> indices,
      SafeList<Object> pool, String name) {
    if (indices == null) {
      return;
    }
    context.path.add(name);
    for (var i = 0; i < indices.length; i++) {
      if (indices[i] != -1 && pool[indices[i]] == null) {
        context.addIssue(LinkError.unresolvedReference,
            index: i, args: [indices[i]]);
      }
    }
    context.path.removeLast();
  }
}

/// The triggers a node has, one of each type at most.
class MPEGNodeInteractivity extends GltfProperty {
  final SafeList<MPEGNodeInteractivityTrigger> triggers;

  MPEGNodeInteractivity._(
      this.triggers, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGNodeInteractivity fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, const <String>[INTERACTIVITY_TRIGGERS], context);
    }
    final triggers = getObjectList(map, INTERACTIVITY_TRIGGERS, context,
        MPEGNodeInteractivityTrigger.fromMap,
        req: true);
    if (context.validate) {
      // The schema file: "Only distinct types are allowed."
      final seen = <int>{};
      context.path.add(INTERACTIVITY_TRIGGERS);
      triggers.forEachWithIndices((i, trigger) {
        if (trigger.type != -1 && !seen.add(trigger.type)) {
          context.path.add(i.toString());
          context.addIssue(SemanticError.mpegInteractivityDuplicateTriggerType,
              name: TYPE, args: [trigger.type]);
          context.path.removeLast();
        }
      });
      context.path.removeLast();
    }
    return MPEGNodeInteractivity._(
        triggers,
        getExtensions(map, MPEGNodeInteractivity, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(INTERACTIVITY_TRIGGERS);
    triggers.forEachWithIndices((i, trigger) {
      context.path.add(i.toString());
      trigger.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGNodeInteractivityTrigger extends GltfProperty {
  final int type;
  final int colliderIndex;
  final int meshIndex;
  final List<int> nodeIndices;
  final SafeList<MPEGInteractivityPrimitive> primitives;

  MPEGNodeInteractivityTrigger._(
      this.type,
      this.colliderIndex,
      this.meshIndex,
      this.nodeIndices,
      this.primitives,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGNodeInteractivityTrigger fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_NODE_INTERACTIVITY_TRIGGER_MEMBERS, context);
    }
    final type = getUint(map, TYPE, context,
        req: true, list: MPEG_INTERACTIVITY_TRIGGER_TYPES);
    _checkRequired(map, context, 'node trigger', type,
        MPEG_NODE_INTERACTIVITY_TRIGGER_REQUIRED);

    getBool(map, 'isStatic', context, def: true);
    getBool(map, 'usePhysics', context);
    getBool(map, 'needPreciseCollisionDetection', context);
    // Clause 8.2.2.2: damping is a non-negative value
    getFloat(map, 'linearDamping', context, def: 0, min: 0);
    getFloat(map, 'angularDamping', context, def: 0, min: 0);
    getBool(map, 'useGravity', context);
    getFloat(map, 'mass', context, def: 1);
    getFloat(map, 'restitution', context, min: 0);
    getFloat(map, 'staticFriction', context, def: 0.5, min: 0);
    getFloat(map, 'dynamicFriction', context, min: 0);
    getBool(map, 'allowOcclusion', context);
    getFloat(map, 'upperDistanceWeight', context, def: 1);
    getFloat(map, 'lowerDistanceWeight', context, def: 1);
    getStringArray(map, 'userInputParameters', context, nonEmpty: true);
    getBool(map, 'allowsPartialOcclusion', context);

    return MPEGNodeInteractivityTrigger._(
        type,
        getIndex(map, 'collider', context, req: false),
        getIndex(map, 'mesh', context, req: false),
        getIndexList(map, INTERACTIVITY_NODES, context, nonEmpty: true),
        getObjectList(map, INTERACTIVITY_PRIMITIVES, context,
            MPEGInteractivityPrimitive.fromMap),
        getExtensions(map, MPEGNodeInteractivityTrigger, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    resolveNodes(gltf, context, nodeIndices, INTERACTIVITY_NODES);
    for (final entry in <String, int>{
      'collider': colliderIndex,
      'mesh': meshIndex
    }.entries) {
      if (entry.value == -1) {
        continue;
      }
      final mesh = gltf.meshes[entry.value];
      if (mesh == null) {
        if (context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              name: entry.key, args: [entry.value]);
        }
      } else {
        mesh.markAsUsed();
      }
    }
  }
}
