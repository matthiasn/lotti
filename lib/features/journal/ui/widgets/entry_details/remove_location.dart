import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/journal_repository.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Deletes where an entry was made, with the names of the place, once that is
/// confirmed. The entry stays. [message] is what the question says.
Future<void> confirmRemoveLocation(
  BuildContext context,
  String entryId, {
  required String message,
}) async {
  final messages = context.messages;
  final repository = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(journalRepositoryProvider);
  final isSure = await showConfirmationModal(
    context: context,
    title: messages.dailyOsNextMapRemovePlaceTitle,
    message: message,
    confirmLabel: messages.dailyOsNextMapRemovePlace,
  );
  if (!isSure || await repository.removeGeolocation(entryId)) return;
  if (context.mounted) {
    context.showToast(
      tone: DesignSystemToastTone.error,
      title: messages.dailyOsNextMapRemovePlaceFailed,
    );
  }
}
