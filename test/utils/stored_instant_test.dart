import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/utils/stored_instant.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

// `TZDateTime` carries its own zone, so the same components read in Berlin
// and in Tokyo exist side by side here, and the cases discriminate on any
// host, UTC runners included.
void main() {
  setUpAll(tz_data.initializeTimeZones);

  late tz.Location berlin;
  late tz.Location tokyo;

  setUp(() {
    berlin = tz.getLocation('Europe/Berlin');
    tokyo = tz.getLocation('Asia/Tokyo');
  });

  group('storedInstant', () {
    // Written in Berlin at 09:20 summer time, read by any device: the
    // components and the recorded offset name 07:20 UTC wherever the reader
    // sits, which the device's own zone could not.
    test('turns stored components and their offset into one instant', () {
      expect(
        storedInstant(DateTime(2026, 8, 15, 9, 20, 5, 7, 9), 120),
        DateTime.utc(2026, 8, 15, 7, 20, 5, 7, 9),
      );
      expect(
        storedInstant(DateTime(2026, 8, 15, 1, 30), -300),
        DateTime.utc(2026, 8, 15, 6, 30),
      );
    });

    test('names the same instant whichever zone parsed the components', () {
      // "2026-08-18T00:30" as Berlin and Tokyo each parse it, beside the
      // writer's offset of +02:00.
      final inBerlin = tz.TZDateTime(berlin, 2026, 8, 18, 0, 30);
      final inTokyo = tz.TZDateTime(tokyo, 2026, 8, 18, 0, 30);
      expect(inBerlin.toUtc().isAtSameMomentAs(inTokyo.toUtc()), isFalse);

      final meant = DateTime.utc(2026, 8, 17, 22, 30);
      expect(storedInstant(inBerlin, 120), meant);
      expect(storedInstant(inTokyo, 120), meant);
    });

    test('takes a UTC value, or one without an offset, as it is', () {
      final utc = DateTime.utc(2026, 8, 15, 9, 20);
      final local = DateTime(2026, 8, 15, 9, 20);

      expect(storedInstant(utc, 120), utc);
      expect(storedInstant(local, null), local.toUtc());
    });
  });

  group('editInstant', () {
    test('reads a stamp without an offset as UTC, whichever zone parsed it, '
        'so every device ranks two edits the same way', () {
      final inBerlin = tz.TZDateTime(berlin, 2026, 8, 18, 12);
      final inTokyo = tz.TZDateTime(tokyo, 2026, 8, 18, 12);
      final meant = DateTime.utc(2026, 8, 18, 12);

      expect(editInstant(inBerlin, null), meant);
      expect(editInstant(inTokyo, null), meant);
      // storedInstant reads it in each zone: two different instants.
      expect(
        storedInstant(inBerlin, null),
        isNot(storedInstant(inTokyo, null)),
      );
    });

    test('reads a stamp with an offset as storedInstant does', () {
      final stamp = DateTime(2026, 8, 15, 9, 20);
      expect(editInstant(stamp, 120), storedInstant(stamp, 120));
    });
  });
}
