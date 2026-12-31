import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:material_ui/material_ui.dart';

/// What the documents feature, which ranks above agents, puts into a task's
/// chat.
abstract interface class DocumentChatSlots {
  /// Under a chat opened to have a document written, the way to write it by
  /// hand instead.
  Widget writeByHand({required String taskId});

  /// Over the field of a chat about a document, the oldest of [documentIds] that
  /// is there: which one, and [onLetGo] to talk about the whole task instead.
  Widget about({
    required String taskId,
    required List<String> documentIds,
    required VoidCallback onLetGo,
  });

  /// The version that applying [item] under [effectKey] wrote: what it did, the
  /// way to it in the text and — on the chat's latest answer, [isLatest] — the
  /// way back.
  Widget written({
    required String taskId,
    required ChangeItem item,
    required String effectKey,
    required bool isLatest,
  });
}

/// Null until the composition root wires the documents feature's, and while
/// documents are switched off.
final documentChatSlotsProvider = Provider<DocumentChatSlots?>(
  (ref) => null,
  name: 'documentChatSlotsProvider',
);
