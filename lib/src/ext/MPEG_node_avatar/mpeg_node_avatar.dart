// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 8.3 (MPEG_node_
// avatar, Tables 53 and 54) and the JSON schemas of
// https://github.com/MPEGGroup/Scene-Description
// (MPEG_node_avatar.*.schema.json, BSD-3-Clause, (c) ISO/IEC).
library gltf.extensions.mpeg_node_avatar;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';

const String AVATAR_MAPPINGS = 'mappings';
const String AVATAR_PATH = 'path';
const String AVATAR_NODE = 'node';

const List<String> MPEG_NODE_AVATAR_MEMBERS = <String>[TYPE, AVATAR_MAPPINGS];
const List<String> MPEG_NODE_AVATAR_MAPPING_MEMBERS = <String>[
  AVATAR_PATH,
  AVATAR_NODE
];

const Extension mpegNodeAvatarExtension =
    Extension('MPEG_node_avatar', <Type, ExtensionDescriptor>{
  Node: ExtensionDescriptor(MPEGNodeAvatar.fromMap)
});

/// Signals that the meshes of a node are reconstructed from an avatar.
class MPEGNodeAvatar extends GltfProperty {
  final String type;
  final SafeList<MPEGNodeAvatarMapping> mappings;

  MPEGNodeAvatar._(this.type, this.mappings, Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGNodeAvatar fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_NODE_AVATAR_MEMBERS, context);
    }
    final type = getString(map, TYPE, context, req: true);
    // Table 53: the type is a URN; the schema file states the format uri
    if (context.validate && type != null && !(Uri.tryParse(type)?.hasScheme ?? false)) {
      context.addIssue(SemanticError.mpegNodeAvatarTypeNotUri,
          name: TYPE, args: [type]);
    }
    // Table 53: mappings is mandatory; the schema file sets no minimum length
    final mappingValue = map[AVATAR_MAPPINGS];
    final mappings = mappingValue is List<Object> && mappingValue.isEmpty
        ? SafeList<MPEGNodeAvatarMapping>.empty(AVATAR_MAPPINGS)
        : getObjectList(map, AVATAR_MAPPINGS, context,
            MPEGNodeAvatarMapping.fromMap,
            req: true);
    return MPEGNodeAvatar._(type, mappings,
        getExtensions(map, MPEGNodeAvatar, context), getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(AVATAR_MAPPINGS);
    mappings.forEachWithIndices((i, mapping) {
      context.path.add(i.toString());
      mapping.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGNodeAvatarMapping extends GltfProperty {
  final String path;
  final int nodeIndex;

  MPEGNodeAvatarMapping._(this.path, this.nodeIndex,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGNodeAvatarMapping fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_NODE_AVATAR_MAPPING_MEMBERS, context);
    }
    return MPEGNodeAvatarMapping._(
        getString(map, AVATAR_PATH, context, req: true),
        getIndex(map, AVATAR_NODE, context),
        getExtensions(map, MPEGNodeAvatarMapping, context),
        getExtras(map, context));
  }

  Node _node;
  Node get node => _node;

  void link(Gltf gltf, Context context) {
    if (nodeIndex == -1) {
      return;
    }
    _node = gltf.nodes[nodeIndex];
    if (context.validate) {
      if (_node == null) {
        context.addIssue(LinkError.unresolvedReference,
            name: AVATAR_NODE, args: [nodeIndex]);
      } else {
        _node.markAsUsed();
      }
    }
  }
}
