import 'package:gltf/src/base/gltf.dart';
import 'package:gltf/src/context.dart';
import 'package:gltf/src/ext/mpeg_extension_names.dart';
import 'package:test/test.dart';

Map<String, Object> _asset(List<Object> extensionsUsed) => <String, Object>{
      'asset': <String, Object>{'version': '2.0'},
      'extensionsUsed': extensionsUsed,
    };

List<String> _issues(List<Object> extensionsUsed) {
  final context = Context();
  Gltf.fromMap(_asset(extensionsUsed), context);
  return <String>[
    for (final issue in context.issues)
      if (issue.type.code.startsWith('MPEG_') ||
          issue.type.code == 'UNSUPPORTED_EXTENSION')
        '${issue.type.code} ${issue.pointer}'
  ];
}

void main() {
  group('getMpegExtensionHints', () {
    // The names of Table 2 of ISO/IEC 23090-14:2024(E), as the table lists them.
    const table2 = <String>[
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

    test('the names of the list are those of Table 2', () {
      expect(MPEG_EXTENSION_NAMES, table2);
    });

    test('the 19 names of Table 2 are known', () {
      expect(table2, hasLength(19));
      for (final name in table2) {
        expect(getMpegExtensionHints(name), isNull, reason: name);
      }
    });

    test('a name without the MPEG_ prefix is not concerned', () {
      for (final name in ['KHR_lights_punctual', 'EXT_texture_webp', 'MPEG', '']) {
        expect(getMpegExtensionHints(name), isNull, reason: name);
      }
    });

    test('an earlier or shortened name points to the name of the table', () {
      expect(getMpegExtensionHints('MPEG_avatar'), ['MPEG_node_avatar']);
      expect(getMpegExtensionHints('MPEG_haptics'), ['MPEG_haptic']);
      expect(getMpegExtensionHints('MPEG_light_punctual'),
          ['MPEG_lights_punctual']);
      expect(getMpegExtensionHints('MPEG_lights_texture'),
          ['MPEG_lights_texture_based']);
      expect(getMpegExtensionHints('MPEG_interactivity'),
          ['MPEG_scene_interactivity', 'MPEG_node_interactivity']);
      expect(getMpegExtensionHints('MPEG_Media'), ['MPEG_media']);
    });

    test('a name that resembles none has no hint', () {
      expect(getMpegExtensionHints('MPEG_unicorn'), isEmpty);
    });
  });

  group('extensionsUsed', () {
    test('an MPEG_ name that Table 2 lacks is a warning with the hint', () {
      final context = Context();
      Gltf.fromMap(_asset(<Object>['MPEG_avatar']), context);
      final warnings = context.warnings
          .where((i) => i.type.code == 'MPEG_UNKNOWN_EXTENSION')
          .toList();
      expect(warnings, hasLength(1));
      expect(warnings.single.pointer, '/extensionsUsed/0');
      expect(warnings.single.message, contains('MPEG_node_avatar'));
    });

    test('without a hint the message has no list', () {
      final context = Context();
      Gltf.fromMap(_asset(<Object>['MPEG_unicorn']), context);
      final warning = context.warnings
          .singleWhere((i) => i.type.code == 'MPEG_UNKNOWN_EXTENSION');
      expect(warning.message, isNot(contains('Similar')));
    });

    test('a name that Table 2 lists, supported or not, has no warning', () {
      expect(_issues(<Object>['MPEG_haptic', 'MPEG_node_avatar']), [
        'UNSUPPORTED_EXTENSION /extensionsUsed/0',
        'UNSUPPORTED_EXTENSION /extensionsUsed/1',
      ]);
      expect(_issues(<Object>['MPEG_anchor']), isEmpty);
    });

    test('other prefixes have no warning', () {
      expect(_issues(<Object>['VENDOR_thing']),
          ['UNSUPPORTED_EXTENSION /extensionsUsed/0']);
    });

    test('the unsupported information stays', () {
      expect(_issues(<Object>['MPEG_avatar']), [
        'UNSUPPORTED_EXTENSION /extensionsUsed/0',
        'MPEG_UNKNOWN_EXTENSION /extensionsUsed/0',
      ]);
    });
  });
}
