import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/notifications/state/voice_note_task_maker.dart';

void main() {
  test('is absent until the composition root binds it', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(voiceNoteTaskMakerProvider), isNull);
  });
}
