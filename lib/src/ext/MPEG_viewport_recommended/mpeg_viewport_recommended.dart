// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 5.5.1
// (MPEG_viewport_recommended, Table 19). The PDF governs this extension: the
// files of the MPEG repository (MPEG_viewport_recommended.*.schema.json,
// BSD-3-Clause, (c) ISO/IEC) are older than the PDF. Table 19 defines the
// extension object as one viewport; the schema file requires a viewports
// array of viewports. Both forms are read.
library gltf.extensions.mpeg_viewport_recommended;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';
import 'package:gltf/src/gl.dart' as gl;

const String VIEWPORT_VIEWPORTS = 'viewports';
const String VIEWPORT_TRANSLATION = 'translation';
const String VIEWPORT_ROTATION = 'rotation';
const String VIEWPORT_PARAMETERS = 'parameters';

const List<String> MPEG_VIEWPORT_MEMBERS = <String>[
  NAME,
  VIEWPORT_TRANSLATION,
  VIEWPORT_ROTATION,
  TYPE,
  VIEWPORT_PARAMETERS
];

const List<String> MPEG_VIEWPORT_RECOMMENDED_MEMBERS = <String>[
  ...MPEG_VIEWPORT_MEMBERS,
  VIEWPORT_VIEWPORTS
];

const Extension mpegViewportRecommendedExtension =
    Extension('MPEG_viewport_recommended', <Type, ExtensionDescriptor>{
  Scene: ExtensionDescriptor(MPEGViewportRecommended.fromMap)
});

class MPEGViewportRecommended extends GltfProperty {
  /// The extension object read as one viewport (Table 19).
  final MPEGViewportRecommendedViewport viewport;

  /// The viewports of the form of the schema file.
  final SafeList<MPEGViewportRecommendedViewport> viewports;

  MPEGViewportRecommended._(this.viewport, this.viewports,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGViewportRecommended fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_VIEWPORT_RECOMMENDED_MEMBERS, context);
    }

    final viewport = MPEGViewportRecommendedViewport._read(map, context);

    SafeList<MPEGViewportRecommendedViewport> viewports;
    final viewportMaps = map.containsKey(VIEWPORT_VIEWPORTS)
        ? getMapList(map, VIEWPORT_VIEWPORTS, context)
        : null;
    if (viewportMaps != null) {
      viewports = SafeList<MPEGViewportRecommendedViewport>(
          viewportMaps.length, VIEWPORT_VIEWPORTS);
      context.path.add(VIEWPORT_VIEWPORTS);
      for (var i = 0; i < viewportMaps.length; i++) {
        context.path.add(i.toString());
        viewports[i] = MPEGViewportRecommendedViewport.fromMap(
            viewportMaps[i], context);
        context.path.removeLast();
      }
      context.path.removeLast();
    } else {
      viewports = SafeList<MPEGViewportRecommendedViewport>.empty(
          VIEWPORT_VIEWPORTS);
    }
    if (context.validate && !map.containsKey(VIEWPORT_VIEWPORTS)) {
      context.addIssue(SemanticError.mpegViewportRecommendedSchemaText);
    }

    return MPEGViewportRecommended._(
        viewport,
        viewports,
        getExtensions(map, MPEGViewportRecommended, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    viewport.link(gltf, context);
    context.path.add(VIEWPORT_VIEWPORTS);
    viewports.forEachWithIndices((i, v) {
      context.path.add(i.toString());
      v.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

/// A recommended viewport: the translation and the rotation of the camera
/// object, its type and its parameters, the three first as timed data of an
/// accessor.
class MPEGViewportRecommendedViewport extends GltfProperty {
  final String name;
  final int translationIndex;
  final int rotationIndex;
  final String type;
  final int parametersIndex;

  MPEGViewportRecommendedViewport._(
      this.name,
      this.translationIndex,
      this.rotationIndex,
      this.type,
      this.parametersIndex,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGViewportRecommendedViewport fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_VIEWPORT_MEMBERS, context);
    }
    return _read(map, context);
  }

  static MPEGViewportRecommendedViewport _read(
          Map<String, Object> map, Context context) =>
      MPEGViewportRecommendedViewport._(
          getString(map, NAME, context),
          getIndex(map, VIEWPORT_TRANSLATION, context, req: false),
          getIndex(map, VIEWPORT_ROTATION, context, req: false),
          getString(map, TYPE, context, def: 'perspective'),
          getIndex(map, VIEWPORT_PARAMETERS, context, req: false),
          getExtensions(map, MPEGViewportRecommendedViewport, context),
          getExtras(map, context));

  Accessor _translation;
  Accessor _rotation;
  Accessor _parameters;

  Accessor get translation => _translation;
  Accessor get rotation => _rotation;
  Accessor get parameters => _parameters;

  @override
  void link(Gltf gltf, Context context) {
    // Clause 5.5.1.2: the componentType of the referenced accessor shall be
    // FLOAT and the type VEC3 (translation), VEC4 (rotation) or VEC4
    // (parameters).
    _translation = getAccessorOfFormat(gltf, context, translationIndex,
        name: VIEWPORT_TRANSLATION, componentType: gl.FLOAT, type: VEC3);
    _rotation = getAccessorOfFormat(gltf, context, rotationIndex,
        name: VIEWPORT_ROTATION, componentType: gl.FLOAT, type: VEC4);
    _parameters = getAccessorOfFormat(gltf, context, parametersIndex,
        name: VIEWPORT_PARAMETERS, componentType: gl.FLOAT, type: VEC4);
  }
}
