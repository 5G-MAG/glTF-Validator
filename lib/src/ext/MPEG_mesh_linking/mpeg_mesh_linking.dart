// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 5.3.2
// (MPEG_mesh_linking, Table 12) and the JSON schema of
// https://github.com/MPEGGroup/Scene-Description
// (MPEG_mesh_linking.schema.json, BSD-3-Clause, (c) ISO/IEC).
library gltf.extensions.mpeg_mesh_linking;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';
import 'package:gltf/src/gl.dart' as gl;

const String MESH_LINKING_CORRESPONDENCE = 'correspondence';
const String MESH_LINKING_MESH = 'mesh';
const String MESH_LINKING_POSE = 'pose';
const String MESH_LINKING_WEIGHTS = 'weights';

const List<String> MPEG_MESH_LINKING_MEMBERS = <String>[
  MESH_LINKING_CORRESPONDENCE,
  MESH_LINKING_MESH,
  MESH_LINKING_POSE,
  MESH_LINKING_WEIGHTS
];

const Extension mpegMeshLinkingExtension =
    Extension('MPEG_mesh_linking', <Type, ExtensionDescriptor>{
  Mesh: ExtensionDescriptor(MPEGMeshLinking.fromMap)
});

/// Links a dependent mesh to its shadow mesh.
class MPEGMeshLinking extends GltfProperty {
  final int correspondenceIndex;
  final int meshIndex;
  final int poseIndex;
  final int weightsIndex;

  MPEGMeshLinking._(this.correspondenceIndex, this.meshIndex, this.poseIndex,
      this.weightsIndex, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGMeshLinking fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_MESH_LINKING_MEMBERS, context);
    }
    return MPEGMeshLinking._(
        getIndex(map, MESH_LINKING_CORRESPONDENCE, context),
        getIndex(map, MESH_LINKING_MESH, context),
        getIndex(map, MESH_LINKING_POSE, context),
        getIndex(map, MESH_LINKING_WEIGHTS, context, req: false),
        getExtensions(map, MPEGMeshLinking, context),
        getExtras(map, context));
  }

  Accessor _correspondence;
  Mesh _mesh;
  Accessor _pose;
  Accessor _weights;

  Accessor get correspondence => _correspondence;
  Mesh get mesh => _mesh;
  Accessor get pose => _pose;
  Accessor get weights => _weights;

  @override
  void link(Gltf gltf, Context context) {
    // Clause 5.3.2.2: the type of the correspondence accessor shall be
    // SCALAR (its componentType is as indicated in subclause 7.4, not checked
    // here), the pose accessor is FLOAT MAT4 and the weights accessor FLOAT
    // SCALAR.
    _correspondence = getAccessorOfFormat(
        gltf, context, correspondenceIndex,
        name: MESH_LINKING_CORRESPONDENCE, type: SCALAR);
    _pose = getAccessorOfFormat(gltf, context, poseIndex,
        name: MESH_LINKING_POSE, componentType: gl.FLOAT, type: MAT4);
    _weights = getAccessorOfFormat(gltf, context, weightsIndex,
        name: MESH_LINKING_WEIGHTS, componentType: gl.FLOAT, type: SCALAR);

    if (meshIndex != -1) {
      _mesh = gltf.meshes[meshIndex];
      if (context.validate) {
        if (_mesh == null) {
          context.addIssue(LinkError.unresolvedReference,
              name: MESH_LINKING_MESH, args: [meshIndex]);
        } else {
          _mesh.markAsUsed();
        }
      }
    }
  }
}
