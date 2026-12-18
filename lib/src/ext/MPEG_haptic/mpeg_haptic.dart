// SPDX-License-Identifier: Apache-2.0
//
// The checks of this file follow ISO/IEC 23090-14 Annex G.3 (MPEG_haptic and
// MPEG_haptic_material, Tables 72, 73, 76 and 77) and the JSON schemas of
// https://github.com/MPEGGroup/Scene-Description (MPEG_haptic and
// MPEG_haptic_material, BSD-3-Clause, (c) ISO/IEC). The files of the
// repository are newer than the PDF and govern these extensions.
library gltf.extensions.mpeg_haptic;

import 'package:gltf/src/base/gltf_property.dart';
import 'package:gltf/src/ext/extensions.dart';
import 'package:gltf/src/ext/mpeg_members.dart';

const String HAPTIC_OBJECTS = 'hapticObjects';
const String HAPTIC_ACCESSORS = 'accessors';
const String HAPTIC_MATERIALS = 'materials';
const String HAPTIC_MATERIAL_INDEX = 'hapticMaterialIndex';
const String HAPTIC_HAPTIC = 'haptic';
const String HAPTIC_TEXTURE = 'texture';

const List<String> MPEG_HAPTIC_MEMBERS = <String>[HAPTIC_OBJECTS, NAME];
const List<String> MPEG_HAPTIC_OBJECT_MEMBERS = <String>[HAPTIC_ACCESSORS];
const List<String> MPEG_HAPTIC_MATERIAL_ROOT_MEMBERS = <String>[
  HAPTIC_MATERIALS
];
const List<String> MPEG_HAPTIC_MATERIAL_MESH_MEMBERS = <String>[
  HAPTIC_MATERIAL_INDEX
];

/// The haptic properties of a material, each an array of textures.
const List<String> MPEG_HAPTIC_MATERIAL_PROPERTIES = <String>[
  'stiffness',
  'friction',
  'vibrotactileTexture',
  'temperature',
  'vibration',
  'custom'
];

const List<String> MPEG_HAPTIC_MATERIAL_MEMBERS = <String>[
  HAPTIC_HAPTIC,
  ...MPEG_HAPTIC_MATERIAL_PROPERTIES,
  NAME
];

const List<String> MPEG_HAPTIC_TEXTURE_MEMBERS = <String>[HAPTIC_TEXTURE, TYPE];

// The schema file spells the types High_Resolution, Low_Resolution,
// Reference and Other; the text of the specification lists the enumeration as
// HIGH_RESOLUTION, LOW_RESOLUTION, REFERENCE and OTHER. Both are read.
const List<String> MPEG_HAPTIC_TEXTURE_TYPES = <String>[
  'High_Resolution',
  'Low_Resolution',
  'Reference',
  'Other',
  'HIGH_RESOLUTION',
  'LOW_RESOLUTION',
  'REFERENCE',
  'OTHER'
];

const Extension mpegHapticExtension =
    Extension('MPEG_haptic', <Type, ExtensionDescriptor>{
  Gltf: ExtensionDescriptor(MPEGHaptic.fromMap)
});

const Extension mpegHapticMaterialExtension =
    Extension('MPEG_haptic_material', <Type, ExtensionDescriptor>{
  Gltf: ExtensionDescriptor(MPEGHapticMaterial.fromMap),
  Mesh: ExtensionDescriptor(MPEGHapticMaterialMesh.fromMap)
});

/// The haptic objects of the glTF file, each a list of accessors to haptic
/// media.
class MPEGHaptic extends GltfProperty {
  final String name;
  final SafeList<MPEGHapticObject> hapticObjects;

  MPEGHaptic._(this.name, this.hapticObjects, Map<String, Object> extensions,
      Object extras)
      : super(extensions, extras);

  static MPEGHaptic fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_HAPTIC_MEMBERS, context);
    }
    return MPEGHaptic._(
        getString(map, NAME, context),
        getObjectList(map, HAPTIC_OBJECTS, context, MPEGHapticObject.fromMap),
        getExtensions(map, MPEGHaptic, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(HAPTIC_OBJECTS);
    hapticObjects.forEachWithIndices((i, object) {
      context.path.add(i.toString());
      object.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGHapticObject extends GltfProperty {
  final List<int> accessorIndices;

  MPEGHapticObject._(
      this.accessorIndices, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGHapticObject fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_HAPTIC_OBJECT_MEMBERS, context);
    }
    return MPEGHapticObject._(getIndexList(map, HAPTIC_ACCESSORS, context),
        getExtensions(map, MPEGHapticObject, context), getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    if (accessorIndices == null) {
      return;
    }
    context.path.add(HAPTIC_ACCESSORS);
    for (var i = 0; i < accessorIndices.length; i++) {
      if (accessorIndices[i] == -1) {
        continue;
      }
      final accessor = gltf.accessors[accessorIndices[i]];
      if (accessor == null) {
        if (context.validate) {
          context.addIssue(LinkError.unresolvedReference,
              index: i, args: [accessorIndices[i]]);
        }
      } else {
        accessor.markAsUsed();
      }
    }
    context.path.removeLast();
  }
}

/// The haptic materials of the glTF file.
class MPEGHapticMaterial extends GltfProperty {
  final SafeList<MPEGHapticMaterialItem> materials;

  MPEGHapticMaterial._(
      this.materials, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGHapticMaterial fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_HAPTIC_MATERIAL_ROOT_MEMBERS, context);
    }
    return MPEGHapticMaterial._(
        getObjectList(map, HAPTIC_MATERIALS, context,
            MPEGHapticMaterialItem.fromMap,
            req: true),
        getExtensions(map, MPEGHapticMaterial, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    context.path.add(HAPTIC_MATERIALS);
    materials.forEachWithIndices((i, material) {
      context.path.add(i.toString());
      material.link(gltf, context);
      context.path.removeLast();
    });
    context.path.removeLast();
  }
}

class MPEGHapticMaterialItem extends GltfProperty {
  final String name;
  final int hapticIndex;

  /// The textures of each haptic property.
  final Map<String, SafeList<MPEGHapticTexture>> textures;

  MPEGHapticMaterialItem._(this.name, this.hapticIndex, this.textures,
      Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGHapticMaterialItem fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_HAPTIC_MATERIAL_MEMBERS, context);
    }
    return MPEGHapticMaterialItem._(
        getString(map, NAME, context),
        getIndex(map, HAPTIC_HAPTIC, context, req: false),
        <String, SafeList<MPEGHapticTexture>>{
          for (final property in MPEG_HAPTIC_MATERIAL_PROPERTIES)
            property: getObjectList(
                map, property, context, MPEGHapticTexture.fromMap)
        },
        getExtensions(map, MPEGHapticMaterialItem, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    if (hapticIndex != -1 && context.validate) {
      // Table 77: the index of an element of the hapticObjects array of the
      // MPEG_haptic extension
      final haptic = gltf.extensions[mpegHapticExtension.name];
      if (haptic is MPEGHaptic) {
        if (haptic.hapticObjects[hapticIndex] == null) {
          context.addIssue(LinkError.unresolvedReference,
              name: HAPTIC_HAPTIC, args: [hapticIndex]);
        }
      } else {
        context.addIssue(SchemaError.unsatisfiedDependency,
            args: ['/$EXTENSIONS/${mpegHapticExtension.name}']);
      }
    }
    textures.forEach((property, list) {
      context.path.add(property);
      list.forEachWithIndices((i, texture) {
        context.path.add(i.toString());
        texture.link(gltf, context);
        context.path.removeLast();
      });
      context.path.removeLast();
    });
  }
}

class MPEGHapticTexture extends GltfProperty {
  final TextureInfo texture;
  final String type;

  MPEGHapticTexture._(
      this.texture, this.type, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGHapticTexture fromMap(Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_HAPTIC_TEXTURE_MEMBERS, context);
    }
    return MPEGHapticTexture._(
        getObjectFromInnerMap(map, HAPTIC_TEXTURE, context, TextureInfo.fromMap,
            req: true),
        getString(map, TYPE, context,
            req: true, list: MPEG_HAPTIC_TEXTURE_TYPES),
        getExtensions(map, MPEGHapticTexture, context),
        getExtras(map, context));
  }

  void link(Gltf gltf, Context context) {
    if (texture != null) {
      context.path.add(HAPTIC_TEXTURE);
      texture.link(gltf, context);
      context.path.removeLast();
    }
  }
}

/// The haptic material of a mesh, an item of the materials of the glTF file.
class MPEGHapticMaterialMesh extends GltfProperty {
  final int hapticMaterialIndex;

  MPEGHapticMaterialMesh._(
      this.hapticMaterialIndex, Map<String, Object> extensions, Object extras)
      : super(extensions, extras);

  static MPEGHapticMaterialMesh fromMap(
      Map<String, Object> map, Context context) {
    if (context.validate) {
      checkMembers(map, MPEG_HAPTIC_MATERIAL_MESH_MEMBERS, context);
    }
    return MPEGHapticMaterialMesh._(
        getIndex(map, HAPTIC_MATERIAL_INDEX, context),
        getExtensions(map, MPEGHapticMaterialMesh, context),
        getExtras(map, context));
  }

  @override
  void link(Gltf gltf, Context context) {
    if (!context.validate || hapticMaterialIndex == -1) {
      return;
    }
    final root = gltf.extensions[mpegHapticMaterialExtension.name];
    if (root is MPEGHapticMaterial) {
      if (root.materials[hapticMaterialIndex] == null) {
        context.addIssue(LinkError.unresolvedReference,
            name: HAPTIC_MATERIAL_INDEX, args: [hapticMaterialIndex]);
      }
    } else {
      context.addIssue(SchemaError.unsatisfiedDependency,
          args: ['/$EXTENSIONS/${mpegHapticMaterialExtension.name}']);
    }
  }
}
