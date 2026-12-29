import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/events/state/post_event_controller.dart';
import 'package:lotti/features/events/ui/widgets/post_event_sheet.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_post_event_port.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';

/// The events feature behind `tunnelPostEventsProvider`, null while Events are
/// off.
({TunnelEventMaker make, TunnelPostAdder add})? tunnelPostEventsFromEvents(
  Ref ref,
) {
  final enabled =
      ref.watch(configFlagProvider(enableEventsFlag)).value ?? false;
  if (!enabled) return null;
  final db = ref.watch(journalDbProvider);
  final maker = ref.watch(postEventMakerProvider);
  return (
    make: (context, postId) async {
      final post = await db.journalEntityById(postId);
      if (post is! SocialPostEntry || !context.mounted) return null;
      return showPostEventSheet(context, post);
    },
    add: (context, postId, event, {required onTakenBack}) async {
      final post = await db.journalEntityById(postId);
      final linked = post is SocialPostEntry
          ? await maker.add(post, event.id)
          : null;
      if (context.mounted) {
        final messages = context.messages;
        context.showToast(
          tone: linked == null
              ? DesignSystemToastTone.error
              : DesignSystemToastTone.success,
          title: linked == null
              ? messages.eventsFromPostAddFailed
              : messages.eventsFromPostAdded(event.title),
          replaceCurrent: true,
          action: linked == null
              ? null
              : ToastAction(
                  label: messages.designSystemUndoLabel,
                  onPressed: () => maker
                      .takeBack(event.id, linked)
                      .then((_) => onTakenBack())
                      .ignore(),
                ),
        );
      }
      return linked != null;
    },
  );
}
