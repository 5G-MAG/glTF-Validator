// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 5.5.2
// (MPEG_animation_timing, Table 20) and the JSON schema of
// https://github.com/MPEGGroup/Scene-Description
// (MPEG_animation_timing.schema.json, BSD-3-Clause, (c) ISO/IEC).
library gltf.extensions.mpeg_animation_timing;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';
import 'package:gltf/src/gl.dart' as gl;

const String ANIMATION_TIMING_ACCESSOR = 'accessor';

const List<String> MPEG_ANIMATION_TIMING_MEMBERS = <String>[
  ANIMATION_TIMING_ACCESSOR
];

const Extension mpegAnimationTimingExtension =
    Extension('MPEG_animation_timing', <Type, ExtensionDescriptor>{
  Scene: ExtensionDescriptor(MPEGAnimationTiming.fromMap)
});

class MPEGAnimationTiming extends GltfProperty {
  final int accessorIndex;

  MPEGAnimationTiming._(
      this.accessorIndex, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGAnimationTiming fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_ANIMATION_TIMING_MEMBERS, context);
    }
    return MPEGAnimationTiming._(
        getIndex(map, ANIMATION_TIMING_ACCESSOR, context),
        getExtensions(map, MPEGAnimationTiming, context),
        getExtras(map, context));
  }

  Accessor _accessor;
  Accessor get accessor => _accessor;

  @override
  void link(Gltf gltf, Context context) {
    // Clause 5.5.2.2: the componentType of the referenced accessor shall be
    // BYTE and the type shall be SCALAR.
    _accessor = getAccessorOfFormat(gltf, context, accessorIndex,
        name: ANIMATION_TIMING_ACCESSOR, componentType: gl.BYTE, type: SCALAR);
  }
}
