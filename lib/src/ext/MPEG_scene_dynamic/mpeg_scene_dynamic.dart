// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 5.2.4
// (MPEG_scene_dynamic, Table 10) and the JSON schema of
// https://github.com/MPEGGroup/Scene-Description
// (MPEG_scene_dynamic.schema.json, BSD-3-Clause, (c) ISO/IEC).
library gltf.extensions.mpeg_scene_dynamic;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';

const String SCENE_DYNAMIC_MEDIA = 'media';
const String SCENE_DYNAMIC_TRACK = 'track';

const List<String> MPEG_SCENE_DYNAMIC_MEMBERS = <String>[
  SCENE_DYNAMIC_MEDIA,
  SCENE_DYNAMIC_TRACK
];

const Extension mpegSceneDynamicExtension =
    Extension('MPEG_scene_dynamic', <Type, ExtensionDescriptor>{
  Scene: ExtensionDescriptor(MPEGSceneDynamic.fromMap)
});

/// Points to the media of MPEG_media that carries the updates of the scene.
class MPEGSceneDynamic extends GltfProperty {
  final int mediaIndex;
  final int track;

  MPEGSceneDynamic._(this.mediaIndex, this.track,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGSceneDynamic fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_SCENE_DYNAMIC_MEMBERS, context);
    }
    return MPEGSceneDynamic._(
        getIndex(map, SCENE_DYNAMIC_MEDIA, context),
        getIndex(map, SCENE_DYNAMIC_TRACK, context, req: false),
        getExtensions(map, MPEGSceneDynamic, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    if (!context.validate || mediaIndex == -1) {
      return;
    }
    // Clause 5.2.4.2: media is the index of the media described in the
    // MPEG_media extension.
    final mediaObject = gltf.extensions['MPEG_media'];
    if (mediaObject is MPEGMediaObject) {
      if (mediaObject.media[mediaIndex] == null) {
        context.addIssue(LinkError.unresolvedReference,
            name: SCENE_DYNAMIC_MEDIA, args: [mediaIndex]);
      }
    } else {
      context.addIssue(SchemaError.unsatisfiedDependency,
          args: ['/$EXTENSIONS/MPEG_media']);
    }
  }
}
