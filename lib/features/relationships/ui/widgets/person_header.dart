import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/tunnel_view.dart';
import 'package:lotti/features/agents/ui/agent_internals_panel.dart';
import 'package:lotti/features/agents/ui/agent_surface_menu.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/context_menus/design_system_context_menu.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/contacts_service.dart';
import 'package:lotti/features/relationships/state/contact_import_controller.dart';
import 'package:lotti/features/relationships/ui/model/people_list_model.dart';
import 'package:lotti/features/relationships/ui/shared/cadence_pill.dart';
import 'package:lotti/features/relationships/ui/shared/relationship_timestamps.dart';
import 'package:lotti/features/relationships/ui/widgets/contact_link_action.dart';
import 'package:lotti/features/relationships/ui/widgets/person_reminders_pill.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/tunnel_way_in.dart';
import 'package:lotti/widgets/app_bar/glass_action_button.dart';
import 'package:material_ui/material_ui.dart';

/// What the hero's kebab offers: editing the person, the contact-link
/// intents where there is an address book (ADR 0041), the agent's internals,
/// and delete — which says it takes the check-ins with it.
enum PersonMenuAction {
  edit,
  ourTime,
  internals,
  linkContact,
  refreshContact,
  relinkContact,
  delete,
}

/// The hero's overflow menu.
class PersonMenuButton extends ConsumerWidget {
  const new({
    required this.relationship,
    required this.onDelete,
    this.hasAgent = false,
    this.glyphColor,
    this.fill,
    super.key,
  });

  final RelationshipEntry relationship;
  final Future<void> Function() onDelete;

  /// Whether this person has an agent, whose internals the menu then offers.
  final bool hasAgent;

  /// The kebab's glyph. Null is the theme's ink; the hero passes the
  /// photo-neutral glyph while it sits on a banner.
  final Color? glyphColor;

  /// The disc behind the glyph, matching the hero's other actions. Null
  /// where the trigger does not sit on a photograph.
  final Color? fill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.designTokens;
    final messages = context.messages;
    // The trigger sits on the hero, possibly on a photograph; the menu's
    // rows sit on the popup's own surface and keep the theme's ink — the
    // neutral white glyph would vanish on a light popup.
    final triggerInk = glyphColor ?? tokens.colors.text.highEmphasis;
    final contactsSupported = ref.read(contactsServiceProvider).isSupported;
    final linked =
        contactsSupported &&
        contactIsLinkedOnThisDevice(
          relationship,
          ref.watch(contactRefKeyProvider).value,
        );

    final showOurTime = watchTunnelWayIn(
      ref,
      tunnelFilterPath(
        TunnelFilter(TunnelFilterKind.person, relationship.id),
      ),
    );

    void run(PersonMenuAction action) => unawaited(switch (action) {
      // The person editor, a page like the goal editor.
      PersonMenuAction.edit => Future<void>.sync(
        () => beamToNamed('/people/${relationship.id}/edit'),
      ),
      PersonMenuAction.ourTime => Future<void>.sync(() => showOurTime?.call()),
      // The person's agent, in the side sheet over this page: its reports,
      // conversations and what it has cost — never a trip to Settings.
      PersonMenuAction.internals => AgentInternalsPanel.show(
        context: context,
        agentId: relationshipAgentIdFor(relationship.id),
        agentName: null,
        subjectEntityId: relationship.id,
      ),
      PersonMenuAction.linkContact ||
      PersonMenuAction.relinkContact => runContactLinkAction(
        context,
        ref,
        (controller) => controller.linkContact(relationship),
      ),
      PersonMenuAction.refreshContact => runContactLinkAction(
        context,
        ref,
        (controller) => controller.refreshFromContact(relationship),
      ),
      PersonMenuAction.delete => onDelete(),
    });

    DesignSystemContextMenuItem item(
      PersonMenuAction action,
      IconData icon,
      String label, {
      bool destructive = false,
      bool startsGroup = false,
    }) => DesignSystemContextMenuItem(
      key: ValueKey('person-menu-${action.name}'),
      icon: icon,
      label: label,
      isDestructive: destructive,
      onTap: () => run(action),
      startsGroup: startsGroup,
    );

    // The shared agent-surface menu, under the same glass disc the hero's
    // other controls wear — the person's own actions, then the agent's,
    // delete last: the goal page's menu, row for row.
    return AgentSurfaceMenuButton(
      key: const ValueKey('person-menu'),
      semanticsLabel: messages.relationshipMoreActions,
      items: [
        item(
          PersonMenuAction.edit,
          LottiIcons.edit,
          messages.relationshipEditTitle,
        ),
        if (showOurTime != null)
          item(
            PersonMenuAction.ourTime,
            LottiIcons.route,
            messages.timeTunnelOurTime,
          ),
        if (contactsSupported && !linked)
          item(
            PersonMenuAction.linkContact,
            LottiIcons.findPerson,
            messages.relationshipLinkContact,
          ),
        if (linked) ...[
          item(
            PersonMenuAction.refreshContact,
            LottiIcons.contactCard,
            messages.relationshipUpdateFromContact,
          ),
          item(
            PersonMenuAction.relinkContact,
            LottiIcons.findPerson,
            messages.relationshipRelinkContact,
          ),
        ],
        if (hasAgent)
          agentInternalsMenuItem(
            context: context,
            key: ValueKey('person-menu-${PersonMenuAction.internals.name}'),
            onTap: () => run(PersonMenuAction.internals),
            startsGroup: true,
          ),
        item(
          PersonMenuAction.delete,
          LottiIcons.delete,
          messages.relationshipDeleteMenuItem,
          destructive: true,
          startsGroup: true,
        ),
      ],
      triggerBuilder: (context, open) => GlassActionButton(
        key: const ValueKey('person-menu-trigger'),
        tooltip: messages.relationshipMoreActions,
        semanticLabel: messages.relationshipMoreActions,
        fill: fill,
        onTap: open,
        child: Icon(
          LottiIcons.moreVertical,
          size: IconSizes.l,
          color: triggerInk,
        ),
      ),
    );
  }
}

/// Where the two stand, under the cover: the cadence fact on the leading
/// side and the reminders control on the trailing one. On a wide page the
/// row heads the timeline's column, across from the contact buttons, and all
/// of it stands on the trailing side ([alignEnd]).
///
/// [onPlanMeeting] makes the overdue line the way to plan the conversation
/// it asks for.
class PersonStateRow extends StatelessWidget {
  const new({
    required this.item,
    this.onPlanMeeting,
    this.alignEnd = false,
    this.bottomGap = 0,
    super.key,
  });

  final RelationshipListItem item;
  final VoidCallback? onPlanMeeting;
  final bool alignEnd;

  /// The space under the row, which goes when it shows nothing.
  final double bottomGap;

  /// Whether there is anything to say. Not for someone without reminders:
  /// the page's offer card says so and offers the fix, and a pill here said
  /// *No reminders* a second time.
  static bool showsFor(RelationshipListItem item) =>
      peopleCadencePillOf(item).kind != PeopleCadencePillKind.notEnrolled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final pill = peopleCadencePillOf(item);
    final quiet = tokens.colors.text.mediumEmphasis;
    final due = peopleDueDateOf(item);
    if (!showsFor(item)) return const SizedBox.shrink();
    // Overdue shows whether or not a meeting is booked — the list says it
    // either way, and a page that stayed quiet left the reader to work out
    // they were late.
    final facts = [
      relationshipCadencePill(context, item, onOverdueTap: onPlanMeeting),
      if (due != null &&
          (pill.kind == PeopleCadencePillKind.dueSoon ||
              pill.kind == PeopleCadencePillKind.onTrack))
        DsPill(
          key: const ValueKey('person-pill-next-due'),
          variant: DsPillVariant.filled,
          shape: DsPillShape.tag,
          leading: Icon(LottiIcons.today, size: IconSizes.s, color: quiet),
          labelColor: quiet,
          label: messages.relationshipNextDueOn(
            relationshipDayLabelOf(context, due),
          ),
        ),
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: Wrap(
        key: const ValueKey('person-state-row'),
        alignment: alignEnd ? WrapAlignment.end : WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: tokens.spacing.step4,
        runSpacing: tokens.spacing.step2,
        children: [
          Wrap(
            spacing: tokens.spacing.step2,
            runSpacing: tokens.spacing.step2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: facts,
          ),
          // `isEnrolled`, not the raw flag: a dormant or archived person keeps
          // `important` while the runtime clears their reminders.
          if (isEnrolled(item.relationship))
            PersonRemindersPill(relationship: item.relationship),
        ],
      ),
    );
  }
}

/// The cadence fact as one pill, from the list model's own rules so the
/// header and the list never disagree about *due*: a warning `{n}
/// days overdue` when lapsed, `On track` while enrolled — the
/// interval itself is [PersonRemindersPill]'s — and the status word for
/// everyone else.
///
/// Keyed per kind (`<keyPrefix>-due` / `-cadence` / `-status`) so a test can
/// say which fact it expects rather than which text. [onOverdueTap] makes
/// the lapsed pill tappable; the other states read out only.
Widget relationshipCadencePill(
  BuildContext context,
  RelationshipListItem item, {
  String keyPrefix = 'person-pill',
  VoidCallback? onOverdueTap,
}) {
  final tokens = context.designTokens;
  final messages = context.messages;
  final pill = peopleCadencePillOf(item);
  final quiet = tokens.colors.text.mediumEmphasis;

  return switch (pill.kind) {
    // One encoding for a lapsed cadence, shared with the People row: the
    // header spells more of it out, but it must not *look* like a
    // different state.
    PeopleCadencePillKind.overdue => relationshipOverdueLine(
      context,
      lineKey: ValueKey('$keyPrefix-due'),
      label: messages.relationshipDaysOver(pill.daysOver),
      onTap: onOverdueTap,
    ),
    PeopleCadencePillKind.dueSoon || PeopleCadencePillKind.onTrack => DsPill(
      key: ValueKey('$keyPrefix-cadence'),
      variant: DsPillVariant.filled,
      shape: DsPillShape.tag,
      leading: Icon(LottiIcons.confirm, size: IconSizes.s, color: quiet),
      labelColor: quiet,
      // The state alone: the interval rides the reminders pill beside it,
      // which carries it in the overdue state too.
      label: messages.relationshipCadenceOnTrack,
    ),
    PeopleCadencePillKind.notEnrolled ||
    PeopleCadencePillKind.dormant ||
    PeopleCadencePillKind.archived => DsPill(
      key: ValueKey('$keyPrefix-status'),
      variant: DsPillVariant.filled,
      shape: DsPillShape.tag,
      labelColor: quiet,
      label: switch (pill.kind) {
        PeopleCadencePillKind.dormant => messages.relationshipStatusDormant,
        PeopleCadencePillKind.archived => messages.relationshipStatusArchived,
        _ => messages.relationshipNotEnrolled,
      },
    ),
  };
}
