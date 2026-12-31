import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/relationships/repository/person_timeline_repository.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/state/relationships_providers.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/modal/sheet_pages.dart';
import 'package:lotti/widgets/picker/entity_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a sheet for choosing several of the people the user keeps — who
/// was at an event — seeded with [initialSelectedIds].
///
/// Rows toggle a staged set; *Apply* returns it, and dismissing returns
/// null, so nothing is written until the user commits. The caller diffs the
/// result against what was linked before.
Future<Set<String>?> showPersonPicker({
  required BuildContext context,
  required String title,
  required Set<String> initialSelectedIds,
}) {
  // Not disposed: the page is still on screen, sliding out, when the answer
  // arrives, and rebuilds its listeners as it goes.
  final staged = ValueNotifier<Set<String>>({...initialSelectedIds});
  return SheetPages.push<Set<String>>(
    context: context,
    title: title,
    padding: EdgeInsets.zero,
    stickyActionBarBuilder: (footerContext, done) => buildPickerApplyFooter(
      context: footerContext,
      label: footerContext.messages.tasksLabelsSheetApply,
      onTap: () => done(staged.value),
      buttonKey: const ValueKey('person-picker-apply'),
    ),
    builder: (_, _) => PersonPickerSheet(stagedNotifier: staged),
  );
}

/// Picks the people on [entryId] — who was at an event, who a task is with —
/// and writes only the difference: each person added gets the entry on
/// their timeline, each one dropped has it taken off. A write that did not
/// land raises [saveFailedMessage]; the caller's people provider re-reads
/// the links either way, so the page shows what was actually stored.
Future<void> editPeopleOnEntry({
  required BuildContext context,
  required PersonTimelineRepository timeline,
  required String entryId,
  required Set<String> currentIds,
  required String title,
  required String saveFailedMessage,
}) async {
  // As a sheet's next page the picker unmounts [context].
  final messenger = ScaffoldMessenger.of(context);
  final picked = await showPersonPicker(
    context: context,
    title: title,
    initialSelectedIds: currentIds,
  );
  if (picked == null) return;
  final saved = await timeline.setPeopleOn(
    entryId: entryId,
    currentIds: currentIds,
    personIds: picked,
  );
  if (!saved && messenger.mounted) {
    messenger.showDesignSystemToast(
      tone: DesignSystemToastTone.error,
      title: saveFailedMessage,
    );
  }
}

/// The people adapter over [EntityPickerSheet]: everyone on the People
/// page, by name, each with their face, filtered by the search field.
class PersonPickerSheet extends ConsumerWidget {
  const new({required this.stagedNotifier, super.key});

  final ValueNotifier<Set<String>> stagedNotifier;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = [
      for (final item
          in ref.watch(relationshipsListControllerProvider).value ??
              const <RelationshipListItem>[])
        item.relationship,
    ]..sort((a, b) => _name(a).toLowerCase().compareTo(_name(b).toLowerCase()));

    List<PickerItem> entries(String query) => [
      for (final person in people)
        if (personMatchesQuery(person, query)) _item(person),
    ];

    return EntityPickerSheet(
      mode: PickerMode.multi,
      entriesBuilder: entries,
      searchHintText: context.messages.relationshipPickerSearchHint,
      emptyMessage: context.messages.filterSelectionNoMatches,
      stagedNotifier: stagedNotifier,
    );
  }

  static String _name(RelationshipEntry person) => person.data.title;

  static PickerItem _item(RelationshipEntry person) {
    final data = person.data;
    final nickname = data.nickname?.trim();
    return PickerItem(
      id: person.meta.id,
      rowKey: ValueKey('person-picker-row-${person.meta.id}'),
      leading: PersonaAvatar(
        initial: personaInitial(data.title),
        id: person.meta.id,
        imageId: data.avatarImageId,
        crop: data.avatarCrop,
      ),
      title: data.title,
      subtitle: nickname == null || nickname.isEmpty || nickname == data.title
          ? null
          : nickname,
    );
  }
}
