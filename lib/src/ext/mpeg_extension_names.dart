// SPDX-License-Identifier: Apache-2.0
library gltf.extensions.mpeg_extension_names;

/// The extensions of ISO/IEC 23090-14:2024(E), Table 2 (ISO/IEC 12113
/// extensions defined in the document).
const List<String> MPEG_EXTENSION_NAMES = <String>[
  'MPEG_media',
  'MPEG_accessor_timed',
  'MPEG_buffer_circular',
  'MPEG_scene_dynamic',
  'MPEG_texture_video',
  'MPEG_mesh_linking',
  'MPEG_audio_spatial',
  'MPEG_viewport_recommended',
  'MPEG_animation_timing',
  'MPEG_anchor',
  'MPEG_scene_interactivity',
  'MPEG_node_interactivity',
  'MPEG_node_avatar',
  'MPEG_lights_texture_based',
  'MPEG_lights_punctual',
  'MPEG_primitive_V3C',
  'MPEG_sampler_YCbCr',
  'MPEG_haptic',
  'MPEG_haptic_material'
];

const String _prefix = 'MPEG_';

/// For a name that starts with MPEG_ and is not in Table 2, the names of the
/// table that resemble it (one contains the other, or at most two edits
/// apart, case aside); null for any other name.
List<String> getMpegExtensionHints(String name) {
  if (!name.startsWith(_prefix) || MPEG_EXTENSION_NAMES.contains(name)) {
    return null;
  }
  final core = name.substring(_prefix.length).toLowerCase();
  return <String>[
    for (final known in MPEG_EXTENSION_NAMES)
      if (_resembles(core, known.substring(_prefix.length).toLowerCase()))
        known
  ];
}

bool _resembles(String a, String b) {
  if (a.isEmpty) {
    return false;
  }
  return a.contains(b) || b.contains(a) || _distance(a, b) <= 2;
}

// The Levenshtein distance.
int _distance(String a, String b) {
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = <int>[i];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      current.add([previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost]
          .reduce((x, y) => x < y ? x : y));
    }
    previous = current;
  }
  return previous[b.length];
}
