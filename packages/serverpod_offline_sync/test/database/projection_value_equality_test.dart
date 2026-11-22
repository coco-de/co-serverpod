import 'dart:typed_data';

import 'package:serverpod_offline_sync/src/database/merge_utils/unique_resolver.dart';
import 'package:serverpod_serialization/serverpod_serialization.dart';
import 'package:test/test.dart';

void main() {
  group('projectionValuesEqual', () {
    test('compares large SQLite blobs by content', () {
      final first = Uint8List(1024 * 1024)..last = 42;
      final second = Uint8List.fromList(first);

      expect(projectionValuesEqual(first, first), isTrue);
      expect(projectionValuesEqual(first, second), isTrue);
      expect(projectionValuesEqual(first, second.sublist(1)), isFalse);

      second.last = 43;
      expect(projectionValuesEqual(first, second), isFalse);
    });

    test('preserves recursive equality for mixed JSON lists', () {
      expect(
        projectionValuesEqual(
          {
            'values': [1, null, 'text'],
          },
          {
            'values': [1.0, null, 'text'],
          },
        ),
        isTrue,
      );
      expect(projectionValuesEqual([1, null], [1, false]), isFalse);
    });

    test('preserves equality of typed and serialized UUIDs', () {
      const text = 'c0038592-6429-4adb-ba16-30eba0ae30de';
      final uuid = UuidValue.fromString(text);
      final bytes = Uint8List.fromList([
        0xc0,
        0x03,
        0x85,
        0x92,
        0x64,
        0x29,
        0x4a,
        0xdb,
        0xba,
        0x16,
        0x30,
        0xeb,
        0xa0,
        0xae,
        0x30,
        0xde,
      ]);

      expect(projectionValuesEqual(uuid, text), isTrue);
      expect(projectionValuesEqual(uuid, bytes), isTrue);
      expect(projectionValuesEqual(uuid, 'not a UUID'), isFalse);
      expect(tryUuidValue(42), isNull);
    });
  });
}
