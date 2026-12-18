// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 clause 8.4 (MPEG_lights_
// texture_based, Tables 55 to 57, and MPEG_lights_punctual, Table 58) and
// the JSON schemas of https://github.com/MPEGGroup/Scene-Description
// (MPEG_lighting/schema, BSD-3-Clause, (c) ISO/IEC). The schema file of the
// glTF file level object of MPEG_lights_texture_based is not valid JSON in
// the repository, so Tables 55 and 57 are the source for it.
library gltf.extensions.mpeg_lights;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';

const String LIGHTS_LIGHTS = 'lights';
const String LIGHTS_LIGHT = 'light';
const String LIGHTS_NATURE = 'nature';
const String LIGHTS_POSITION = 'position';
const String LIGHTS_PROJECTION = 'projection';
const String LIGHTS_ROTATION_ACCESSOR = 'rotationAccessor';
const String LIGHTS_INTENSITY_ACCESSOR = 'intensityAccessor';
const String LIGHTS_IRRADIANCE_ACCESSOR = 'irradianceAccessor';
const String LIGHTS_SPECULAR_IMAGES = 'specularImages';
const String LIGHTS_COLOR_ACCESSOR_PUNCTUAL = 'color_accessor';
const String LIGHTS_INTENSITY_ACCESSOR_PUNCTUAL = 'intensity_accessor';
const String LIGHTS_RANGE_ACCESSOR_PUNCTUAL = 'range_accessor';

const String PROJECTION_EQUIRECTANGULAR = 'EQUIRECTANGULAR';
const String PROJECTION_CUBEMAP = 'CUBEMAP';

const List<String> MPEG_LIGHTS_NATURES = <String>[
  'PHYSICAL',
  'VIRTUAL',
  'PHYSICAL_VIRTUAL',
  'UNSPECIFIED'
];

const List<String> MPEG_LIGHTS_PROJECTIONS = <String>[
  PROJECTION_EQUIRECTANGULAR,
  PROJECTION_CUBEMAP
];

const List<String> MPEG_LIGHTS_TEXTURE_BASED_MEMBERS = <String>[LIGHTS_LIGHTS];

const List<String> MPEG_LIGHTS_TEXTURE_BASED_LIGHT_MEMBERS = <String>[
  NAME,
  LIGHTS_NATURE,
  LIGHTS_POSITION,
  LIGHTS_PROJECTION,
  LIGHTS_ROTATION_ACCESSOR,
  LIGHTS_INTENSITY_ACCESSOR,
  LIGHTS_IRRADIANCE_ACCESSOR,
  LIGHTS_SPECULAR_IMAGES
];

const List<String> MPEG_LIGHTS_TEXTURE_BASED_SCENE_MEMBERS = <String>[
  LIGHTS_LIGHT
];

const List<String> MPEG_LIGHTS_PUNCTUAL_MEMBERS = <String>[
  LIGHTS_LIGHT,
  LIGHTS_NATURE,
  LIGHTS_COLOR_ACCESSOR_PUNCTUAL,
  LIGHTS_INTENSITY_ACCESSOR_PUNCTUAL,
  LIGHTS_RANGE_ACCESSOR_PUNCTUAL
];

const Extension mpegLightsTextureBasedExtension =
    Extension('MPEG_lights_texture_based', <Type, ExtensionDescriptor>{
  Gltf: ExtensionDescriptor(MPEGLightsTextureBased.fromMap),
  Scene: ExtensionDescriptor(MPEGLightsTextureBasedScene.fromMap)
});

const Extension mpegLightsPunctualExtension =
    Extension('MPEG_lights_punctual', <Type, ExtensionDescriptor>{
  Gltf: ExtensionDescriptor(MPEGLightsPunctual.fromMap)
});

/// The image-based lights, defined at the glTF file level.
class MPEGLightsTextureBased extends GltfProperty {
  final SafeList<MPEGLightsTextureBasedLight> lights;

  MPEGLightsTextureBased._(
      this.lights, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGLightsTextureBased fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_LIGHTS_TEXTURE_BASED_MEMBERS, context);
    }
    return MPEGLightsTextureBased._(
        getObjectList(map, LIGHTS_LIGHTS, context,
            MPEGLightsTextureBasedLight.fromMap,
            req: true),
        getExtensions(map, MPEGLightsTextureBased, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(LIGHTS_LIGHTS);
    lights.forEachWithIndices((i, light) {
      context.path.add(i.toString());
      light.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGLightsTextureBasedLight extends GltfProperty {
  final String name;
  final String nature;
  final List<double> position;
  final String projection;
  final int rotationAccessorIndex;
  final int intensityAccessorIndex;
  final int irradianceAccessorIndex;
  final List<int> specularImages;

  MPEGLightsTextureBasedLight._(
      this.name,
      this.nature,
      this.position,
      this.projection,
      this.rotationAccessorIndex,
      this.intensityAccessorIndex,
      this.irradianceAccessorIndex,
      this.specularImages,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGLightsTextureBasedLight fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_LIGHTS_TEXTURE_BASED_LIGHT_MEMBERS, context);
    }
    final projection = getString(map, LIGHTS_PROJECTION, context,
        def: PROJECTION_EQUIRECTANGULAR, list: MPEG_LIGHTS_PROJECTIONS);
    final specularImages = getIndexList(map, LIGHTS_SPECULAR_IMAGES, context,
        req: true, nonEmpty: true);

    if (context.validate && specularImages != null && specularImages.isNotEmpty) {
      // Table 56: the length of the array shall be equal to "1" or "6"
      if (specularImages.length != 1 && specularImages.length != 6) {
        context.addIssue(SchemaError.arrayLengthNotInList,
            name: LIGHTS_SPECULAR_IMAGES,
            args: [specularImages.length, const <int>[1, 6]]);
      } else if (specularImages.length == 6 &&
          projection != PROJECTION_CUBEMAP) {
        context.addIssue(SemanticError.mpegLightsTextureBasedSixImages,
            name: LIGHTS_PROJECTION);
      }
    }

    return MPEGLightsTextureBasedLight._(
        getString(map, NAME, context),
        getString(map, LIGHTS_NATURE, context,
            def: 'PHYSICAL', list: MPEG_LIGHTS_NATURES),
        getFloatList(map, LIGHTS_POSITION, context,
            lengthsList: const <int>[3], def: const <double>[0, 0, 0]),
        projection,
        getIndex(map, LIGHTS_ROTATION_ACCESSOR, context, req: false),
        getIndex(map, LIGHTS_INTENSITY_ACCESSOR, context, req: false),
        getIndex(map, LIGHTS_IRRADIANCE_ACCESSOR, context),
        specularImages,
        getExtensions(map, MPEGLightsTextureBasedLight, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    getAccessorOfFormat(gltf, context, rotationAccessorIndex,
        name: LIGHTS_ROTATION_ACCESSOR);
    getAccessorOfFormat(gltf, context, intensityAccessorIndex,
        name: LIGHTS_INTENSITY_ACCESSOR);
    getAccessorOfFormat(gltf, context, irradianceAccessorIndex,
        name: LIGHTS_IRRADIANCE_ACCESSOR);
    if (specularImages == null) {
      return;
    }
    context.path.add(LIGHTS_SPECULAR_IMAGES);
    for (var i = 0; i < specularImages.length; i++) {
      if (specularImages[i] == -1) {
        continue;
      }
      final texture = gltf.textures[specularImages[i]];
      if (texture == null) {
        if (context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              index: i, args: [specularImages[i]]);
        }
      } else {
        texture.markAsUsed();
      }
    }
    context.path.removeLast();
  }
}

/// The references to the image-based lights, at the scene level.
class MPEGLightsTextureBasedScene extends GltfProperty {
  final List<int> lightIndices;

  MPEGLightsTextureBasedScene._(
      this.lightIndices, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGLightsTextureBasedScene fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_LIGHTS_TEXTURE_BASED_SCENE_MEMBERS, context);
    }
    return MPEGLightsTextureBasedScene._(
        getIndexList(map, LIGHTS_LIGHT, context, req: true, nonEmpty: true),
        getExtensions(map, MPEGLightsTextureBasedScene, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    final root = gltf.extensions[mpegLightsTextureBasedExtension.name];
    if (root is MPEGLightsTextureBased) {
      if (lightIndices == null) {
        return;
      }
      context.path.add(LIGHTS_LIGHT);
      for (var i = 0; i < lightIndices.length; i++) {
        if (lightIndices[i] != -1 &&
            root.lights[lightIndices[i]] == null &&
            context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              index: i, args: [lightIndices[i]]);
        }
      }
      context.path.removeLast();
    } else if (context.validate) {
      context.addIssue(SchemaError.unsatisfiedDependency,
          args: ['/$EXTENSIONS/${mpegLightsTextureBasedExtension.name}']);
    }
  }
}

/// A punctual light of KHR_lights_punctual with timed values, defined at the
/// glTF file level.
class MPEGLightsPunctual extends GltfProperty {
  final int lightIndex;
  final String nature;
  final int colorAccessorIndex;
  final int intensityAccessorIndex;
  final int rangeAccessorIndex;

  MPEGLightsPunctual._(
      this.lightIndex,
      this.nature,
      this.colorAccessorIndex,
      this.intensityAccessorIndex,
      this.rangeAccessorIndex,
      Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGLightsPunctual fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_LIGHTS_PUNCTUAL_MEMBERS, context);
    }
    return MPEGLightsPunctual._(
        getIndex(map, LIGHTS_LIGHT, context),
        getString(map, LIGHTS_NATURE, context,
            req: true, list: MPEG_LIGHTS_NATURES),
        getIndex(map, LIGHTS_COLOR_ACCESSOR_PUNCTUAL, context, req: false),
        getIndex(map, LIGHTS_INTENSITY_ACCESSOR_PUNCTUAL, context, req: false),
        getIndex(map, LIGHTS_RANGE_ACCESSOR_PUNCTUAL, context, req: false),
        getExtensions(map, MPEGLightsPunctual, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    getAccessorOfFormat(gltf, context, colorAccessorIndex,
        name: LIGHTS_COLOR_ACCESSOR_PUNCTUAL);
    getAccessorOfFormat(gltf, context, intensityAccessorIndex,
        name: LIGHTS_INTENSITY_ACCESSOR_PUNCTUAL);
    getAccessorOfFormat(gltf, context, rangeAccessorIndex,
        name: LIGHTS_RANGE_ACCESSOR_PUNCTUAL);

    if (!context.validate || lightIndex == -1) {
      return;
    }
    // Table 58: the index of the item in the array of the lights parameter of
    // the KHR_lights_punctual extension.
    final khr = gltf.extensions[khrLightsPunctualExtension.name];
    if (khr is KhrLightsPunctualGltf) {
      if (khr.lights[lightIndex] == null) {
        context.addIssue(LinkError.unresolvedReference,
            name: LIGHTS_LIGHT, args: [lightIndex]);
      }
    } else {
      context.addIssue(SchemaError.unsatisfiedDependency,
          args: ['/$EXTENSIONS/${khrLightsPunctualExtension.name}']);
    }
  }
}
