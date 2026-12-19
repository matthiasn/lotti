import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/features/tts/model/tts_playback_state.dart';

void main() {
  group('TtsPlaybackState defaults', () {
    test('starts idle with empty progress and no source', () {
      const state = TtsPlaybackState();
      expect(state.status, TtsPlaybackStatus.idle);
      expect(state.sourceId, isNull);
      expect(state.downloadProgress, 0);
      expect(state.position, Duration.zero);
      expect(state.duration, Duration.zero);
      expect(state.errorMessage, isNull);
      expect(state.clip, isNull);
      expect(state.isBusy, isFalse);
    });
  });

  group('isBusy', () {
    test('is true while preparing, playing or paused, false otherwise', () {
      bool busy(TtsPlaybackStatus s) => TtsPlaybackState(status: s).isBusy;
      expect(busy(TtsPlaybackStatus.downloadingModel), isTrue);
      expect(busy(TtsPlaybackStatus.synthesizing), isTrue);
      expect(busy(TtsPlaybackStatus.playing), isTrue);
      expect(busy(TtsPlaybackStatus.paused), isTrue);
      expect(busy(TtsPlaybackStatus.idle), isFalse);
      expect(busy(TtsPlaybackStatus.stopped), isFalse);
      expect(busy(TtsPlaybackStatus.error), isFalse);
    });
  });

  group('isActiveFor', () {
    test('matches only the busy source', () {
      const playingA = TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'task-a',
      );
      expect(playingA.isActiveFor('task-a'), isTrue);
      expect(playingA.isActiveFor('task-b'), isFalse);
    });

    test('is false when idle even if the source id lingers', () {
      const idleA = TtsPlaybackState(sourceId: 'task-a');
      expect(idleA.isActiveFor('task-a'), isFalse);
    });
  });

  group('copyWith', () {
    test('updates only the provided fields', () {
      const base = TtsPlaybackState(sourceId: 'task-a');
      final next = base.copyWith(
        status: TtsPlaybackStatus.synthesizing,
        downloadProgress: 0.4,
      );
      expect(next.status, TtsPlaybackStatus.synthesizing);
      expect(next.downloadProgress, 0.4);
      // Untouched fields are preserved.
      expect(next.sourceId, 'task-a');
    });

    test('can clear nullable fields back to null via the sentinel', () {
      const errored = TtsPlaybackState(
        status: TtsPlaybackStatus.error,
        sourceId: 'task-a',
        errorMessage: 'boom',
      );
      final cleared = errored.copyWith(
        status: TtsPlaybackStatus.idle,
        sourceId: null,
        errorMessage: null,
      );
      expect(cleared.sourceId, isNull);
      expect(cleared.errorMessage, isNull);
    });

    test('preserves nullable fields when not passed', () {
      const errored = TtsPlaybackState(
        sourceId: 'task-a',
        errorMessage: 'boom',
      );
      final next = errored.copyWith(position: const Duration(seconds: 1));
      expect(next.sourceId, 'task-a');
      expect(next.errorMessage, 'boom');
      expect(next.position, const Duration(seconds: 1));
    });
  });

  group('clip', () {
    const playing = TtsPlaybackState(
      status: TtsPlaybackStatus.playing,
      sourceId: 'task-a',
      clip: (path: '/tmp/clip.wav', text: 'Good morning'),
    );

    test('is kept by a copy that does not name it', () {
      final next = playing.copyWith(position: const Duration(seconds: 2));
      expect(next.clip, (path: '/tmp/clip.wav', text: 'Good morning'));
    });

    test('is replaced by a copy that names a new clip', () {
      const next = (path: '/tmp/b.wav', text: 'Good night');
      expect(playing.copyWith(clip: next).clip, next);
    });

    test('is cleared by a copy that names null', () {
      expect(playing.copyWith(clip: null).clip, isNull);
    });

    test('takes part in equality and the hash, words included', () {
      final otherWords = playing.copyWith(
        clip: (path: '/tmp/clip.wav', text: 'Good night'),
      );
      expect(otherWords, isNot(playing));
      expect(
        playing
            .copyWith(clip: (path: '/tmp/clip.wav', text: 'Good morning'))
            .hashCode,
        playing.hashCode,
      );
    });
  });

  group('equality', () {
    test('compares by value', () {
      const a = TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'task-a',
      );
      const b = TtsPlaybackState(
        status: TtsPlaybackStatus.playing,
        sourceId: 'task-a',
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(const TtsPlaybackState()));
    });
  });

  group('a clip still being made', () {
    test('has a final length only once nothing more is on its way', () {
      const growing = TtsPlaybackState(available: Duration(seconds: 3));
      expect(growing.durationIsFinal, isFalse);
      expect(growing.copyWith(available: null).durationIsFinal, isTrue);
      expect(growing.copyWith().available, const Duration(seconds: 3));
    });

    test('what exists of it and the finished source take part in equality', () {
      const a = TtsPlaybackState(
        available: Duration(seconds: 3),
        finishedSourceId: 'task-1',
      );
      expect(
        a,
        const TtsPlaybackState(
          available: Duration(seconds: 3),
          finishedSourceId: 'task-1',
        ),
      );
      expect(a.hashCode, a.copyWith().hashCode);
      expect(a, isNot(a.copyWith(available: Duration.zero)));
      expect(a, isNot(a.copyWith(finishedSourceId: null)));
    });
  });

  test('a reading is estimated at fifteen characters a second', () {
    expect(estimatedSpeechLength(''), Duration.zero);
    expect(estimatedSpeechLength('x' * 30), const Duration(seconds: 2));
  });
}
