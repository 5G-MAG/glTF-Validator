# glTF-Validator

<p align="center">
<img src="web/logos/glTF_RGB_June16.svg" alt="" height="125"/>
</p>

[![Build Status](https://github.com/KhronosGroup/glTF-Validator/workflows/CI/badge.svg)](https://github.com/KhronosGroup/glTF-Validator/actions?query=workflow%3ACI)

Tool to validate [glTF](https://github.com/KhronosGroup/glTF) assets.

Validation is performed against [glTF 2.0](https://www.khronos.org/registry/glTF/specs/2.0/glTF-2.0.html) specification.

Validator writes a validation report (in JSON-format) with all found issues and asset stats.

Live drag-n-drop tool: https://github.khronos.org/glTF-Validator

NPM package: https://www.npmjs.com/package/gltf-validator

NuGet package [Third-party contribution]: https://www.nuget.org/packages/GltfValidator/

## Implemented features

- JSON syntax check and [GLBv2](https://www.khronos.org/registry/glTF/specs/2.0/glTF-2.0.html#glb-file-format-specification) file format correctness.
- Asset description validation
  - All properties and their types from JSON-Schemas (including implicit limitations on valid values).
  - Validity and compatibility of internal references.
  - Correctness of Data URI encoding.
- Binary buffers validation
  - Forbidden or incorrect accessor values (e.g., `NaN`, invalid quaternions, indecomposable matrices, etc).
  - `accessor.min` and `accessor.max` values.
  - Sparse accessors encoding.
  - Animation inputs and outputs.
- Images validation
  - Warning on non-power-of-two dimensions.
  - Warning on unsupported image features (like animations or custom color spaces).
- Extensions validation
  - EXT_texture_webp
  - KHR_animation_pointer (partial)
  - KHR_lights_punctual
  - KHR_materials_anisotropy
  - KHR_materials_clearcoat
  - KHR_materials_dispersion
  - KHR_materials_emissive_strength
  - KHR_materials_ior
  - KHR_materials_iridescence
  - KHR_materials_pbrSpecularGlossiness
  - KHR_materials_sheen
  - KHR_materials_specular
  - KHR_materials_transmission
  - KHR_materials_unlit
  - KHR_materials_variants
  - KHR_materials_volume
  - KHR_mesh_quantization
  - KHR_texture_transform
  - MPEG_media
  - MPEG_accessor_timed
  - MPEG_buffer_circular
  - MPEG_texture_video
  - MPEG_primitive_V3C
  - MPEG_sampler_YCbCr
  - MPEG_anchor
  - MPEG_audio_spatial
  - MPEG_viewport_recommended
  - MPEG_animation_timing
  - MPEG_mesh_linking
  - MPEG_scene_interactivity
  - MPEG_node_interactivity
  - MPEG_scene_dynamic
  - MPEG_lights_texture_based
  - MPEG_lights_punctual
  - MPEG_node_avatar
  - MPEG_haptic
  - MPEG_haptic_material
- [Full list of detectable issues](ISSUES.md).

## Usage

You can use hosted [web front-end tool](https://github.khronos.org/glTF-Validator). It works completely in the browser without any server-side processing.

### Command Line Tool Usage

```text
Usage: gltf_validator [<options>] <input>

Validation report will be written to `<asset_filename>.report.json`.
If <input> is a directory, validation reports will be recursively created for each *.gltf or *.glb asset.

Validation log will be printed to stderr.

Shell return code will be non-zero if at least one error was found.
-o, --[no-]stdout                Print JSON report to stdout instead of writing it to a file. This option cannot be used with directory input.
-r, --[no-]validate-resources    Validate contents of embedded and/or referenced resources (buffers, images).
                                 (defaults to on)
-t, --[no-]write-timestamp       Write UTC timestamp to the validation report.
-p, --[no-]absolute-path         Write absolute asset path to the validation report.
-m, --[no-]messages              Print issue messages to stderr. Otherwise, only total number of issues will be printed.
-a, --[no-]all                   Print all issue messages to stderr. Otherwise, only errors will be printed. Implies --messages.
-c, --config                     YAML configuration file with validation options. See docs/config-example.yaml for details.
-h, --threads                    The number of threads for directory validation. Set to 0 (default) for auto selection.
```

## Building

### Prerequisites

1. Download and install [Dart SDK](https://dart.dev/tools/sdk/archive) for your platform.
2. Add Dart SDK `bin` directory to your PATH.
3. From the repository root directory, run `dart pub get` to get dependencies.

#### Fetching dependencies from behind a corporate firewall

`dart pub get` downloads dependencies from Google's `pub.dev` server over HTTPS. If you need to specify a proxy, follow these steps:

1. Set `https_proxy` or `HTTPS_PROXY` environment variable in form `hostname:port`.
2. If the proxy requires credentials, use this syntax: `username:password@hostname:port`.

`dart pub get` validates server's SSL certificate. If your corporate network interferes with SSL connections, follow these steps to get it running.

1. Save your corporate self-signed root certificate as X.509 file.
2. (Linux only) Try to add your cert to `/etc/pki/tls/certs/ca-bundle.crt` or `/etc/ssl/certs`.
3. If that doesn't work or if you're on Windows, add environment variable `DART_VM_OPTIONS` with value `--root-certs-file=<cert_file>`.

After doing this, `dart pub get` should be able to download dependencies successfully.

#### Clearing Caches

In rare cases, you may encounter various build issues usually caused by previously cached artifacts and/or packages. To clear all caches and re-download the dependencies, do the following steps:

1. Remove the `.dart_tool` directory and the `pubspec.lock` file from the project root directory.
2. Run `dart pub cache clean --force`.
3. Run `dart pub get`.

### Drag-n-Drop Web Tool

To build the drag-n-drop online validation tool (as hosted [here](https://github.khronos.org/glTF-Validator/)), follow these steps after installation:

1. Run `dart run grinder web`.
2. All needed files will be written to `build/web` directory.

To build and package the drag-n-drop online validation tool, follow these steps after installation:

1. Run `dart run grinder web-archive`.
2. An archive will be written to the `build/gltf_validator-VERSION-web.zip` file.

### CLI tool

To build the CLI tool, follow these steps after installation:

1. Run `dart run grinder exe`.
2. Native executable file will be written to `build/bin/gltf_validator` (Linux and macOS) or `build/bin/gltf_validator.exe` (Windows).

To build and package the CLI tool, follow these steps after installation:

1. Run `dart run grinder exe-archive`.
2. An archive will be written to the `build/gltf_validator-VERSION-PLATFORM.tar.xz` (Linux and macOS) or `build/gltf_validator-VERSION-PLATFORM.zip` (Windows) file.

### NPM Package

To build an npm package for use in Node.js environment, follow these steps after installation:

1. Run `dart run grinder npm`.
2. `gltf-validator` npm package will be written to `build/node`.

Refer to the [npm package documentation](https://www.npmjs.com/package/gltf-validator) for additional information.

#### Publishing

To publish an npm package, follow these steps after installation:

1. Run `dart run grinder npm-publish`.
2. `gltf-validator` npm package will be built to `build/node` and published to npm registry using `npm publish`.

### Validation Issues List

To generate [ISSUES.md](ISSUES.md), follow these steps after installation:

1. Run `dart run grinder issues`.
2. `ISSUES.md` file will be written to the repo root.

## MPEG Extensions: Baseline

The MPEG checks follow ISO/IEC 23090-14:2024(E), second edition (April 2024). The members and the "shall" sentences that the checks rest on read the same in the text of the 2025 edition of the second edition. Where the JSON schemas of [MPEGGroup/Scene-Description](https://github.com/MPEGGroup/Scene-Description) (commit 5e39101) are newer than the PDF, they govern the members of an extension; the commit that added each extension says which source it follows.

Not covered: ISO/IEC 23090-14:2025/FDAM 1 (draft of 2026-05-01). It changes some of these extensions: a `recommendedSpatialComputingConfig` object for `MPEG_anchor`, physics and multi-user objects for the interactivity extensions, and a `lights` array in `MPEG_lights_punctual`. Content that follows the amendment gets warnings or errors for the new members.

## MPEG Extension Tests

The MPEG extensions are registered by default for the CLI and library. Their classes and registration descriptors are exported through `package:gltf/gltf.dart`; internal property-name constants remain in their extension libraries.

Run the new extension tests from the repository root:

```sh
dart test test/ext/MPEG_texture_video/mpeg_texture_video_test.dart
dart test test/ext/MPEG_sampler_ycbcr/mpeg_sampler_ycbcr_test.dart
dart test test/ext/MPEG_primitive_v3c/mpeg_primitive_v3c_test.dart
dart test test/ext/MPEG_anchor/mpeg_anchor_test.dart
dart test test/ext/MPEG_audio_spatial/mpeg_audio_spatial_test.dart
dart test test/ext/MPEG_viewport_recommended/mpeg_viewport_recommended_test.dart
dart test test/ext/MPEG_animation_timing/mpeg_animation_timing_test.dart
dart test test/ext/MPEG_mesh_linking/mpeg_mesh_linking_test.dart
dart test test/ext/MPEG_interactivity/mpeg_interactivity_test.dart
dart test test/ext/MPEG_scene_dynamic/mpeg_scene_dynamic_test.dart
dart test test/ext/MPEG_lights/mpeg_lights_test.dart
dart test test/ext/MPEG_node_avatar/mpeg_node_avatar_test.dart
dart test test/ext/MPEG_haptic/mpeg_haptic_test.dart
```

- `MPEG_texture_video`: dimensions, format defaults, malformed properties, and accessor reference resolution.
- `MPEG_sampler_YCbCr`: enum ranges, four-component swizzles, repeated swizzles, and malformed input handling.
- `MPEG_primitive_V3C`: nested atlas and attribute objects, required properties, and accessor/texture references with JSON error paths.
- `MPEG_anchor`: the trackables and anchors at the glTF file level, the properties each trackable type requires, the range of a geolocation, the references from scenes and nodes, scene level against node level, and malformed input handling.
- `MPEG_audio_spatial`: the objects of Tables 13 to 18, source or listener on a node, reverbs at the glTF file level, the lengths of reverbFeed and reverbFeedGain, cluster and HOA sources, accessor references, and malformed input handling.
- `MPEG_viewport_recommended`: the viewport as the extension object and as the items of a viewports array, the format of the translation, rotation and parameters accessors, accessor references, and malformed input handling.
- `MPEG_animation_timing`: the accessor reference, its componentType and type, placement on a scene, and malformed input handling.
- `MPEG_mesh_linking`: the correspondence, pose and weights accessors and their formats, the shadow mesh reference, placement on a mesh, and malformed input handling.
- `MPEG_scene_interactivity` and `MPEG_node_interactivity`: triggers, actions and behaviors, the properties each type must have, the references of behaviors, triggers and actions to triggers, actions, nodes, meshes, materials and media, OpenXR path name strings, one trigger of each type per node, and malformed input handling.
- `MPEG_scene_dynamic`: the media reference against MPEG_media, the track, placement on a scene, and malformed input handling.
- `MPEG_lights_texture_based` and `MPEG_lights_punctual`: the image-based lights of the glTF file and the references of a scene, one or six specular images with the cubemap projection, the light of KHR_lights_punctual, the accessor and texture references, and malformed input handling.
- `MPEG_node_avatar`: the type as a URI, the mappings of avatar paths to nodes, the node references, placement on a node, and malformed input handling.
- `MPEG_haptic` and `MPEG_haptic_material`: the haptic objects and their accessors, the haptic materials with their textures and texture types, the reference of a mesh to a material, the reference of a material to a haptic object, and malformed input handling.
- `extensionsUsed`: a name that starts with `MPEG_` and is not in Table 2 of ISO/IEC 23090-14 is a warning with the names of the table that resemble it (`test/ext/mpeg_extension_names_test.dart`).

These suites exercise default registration through normal asset parsing. The earlier buffer-circular and timed-accessor suites register their extensions explicitly:

```sh
dart test test/ext/MPEG_buffer_circular test/ext/MPEG_accessor_timed
dart test test/ext/MPEG_texture_video test/ext/MPEG_sampler_ycbcr test/ext/MPEG_primitive_v3c
dart test
```

The new checks validate JSON properties and references; they do not decode video or V3C bitstreams. Video format validation currently covers the RGB, BGR, individual color-channel, and depth formats in `MPEG_TEXTURE_VIDEO_FORMATS`. The number of components of a video format is checked against the accessor type. YCbCr pixel formats are not validated yet.

## Contributing

Before making a pull request do the following steps:

1. Run `dart format .` (note the dot) to format all source files.
2. Run `dart analyze` to check that there are no analyzer issues.
3. Run `dart test` to check that the tests pass.
4. Run `dart run grinder all` to check that all targets build.
