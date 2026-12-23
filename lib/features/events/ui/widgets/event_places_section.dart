import 'package:flutter_map/flutter_map.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/components/action_modal/ds_action_modal.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/task_filters/design_system_filter_shared.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/events/ui/widgets/event_section_header.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Where the event happened: a map of the places its entries were recorded.
///
/// Opens on [duringEvent] alone. An entry recorded afterwards can hold the
/// user's home, so the rest of [all] shows only once they ask for it in the
/// sheet behind the header's menu button, and the choice is not remembered.
class EventPlacesSection extends StatefulWidget {
  const new({required this.duringEvent, required this.all, super.key});

  final List<Geolocation> duringEvent;
  final List<Geolocation> all;

  @override
  State<EventPlacesSection> createState() => _EventPlacesSectionState();
}

class _EventPlacesSectionState extends State<EventPlacesSection> {
  // Not disposed: the open sheet can outlive the section, when sync takes the
  // last located entry away, and its switch must still work.
  final ValueNotifier<bool> _showAll = ValueNotifier(false);

  Future<void> _openOptions() => DsActionModal.show<void>(
    context: context,
    title: context.messages.eventsPlacesSection,
    builder: (context) => ValueListenableBuilder(
      valueListenable: _showAll,
      builder: (context, showAll, _) => DesignSystemFilterToggleRow(
        label: context.messages.eventsPlacesShowAll,
        value: showAll,
        onChanged: (value) => _showAll.value = value,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EventSectionHeader(
          title: context.messages.eventsPlacesSection,
          trailing: DesignSystemIconAction(
            icon: LottiIcons.moreVertical,
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
            onPressed: _openOptions,
          ),
        ),
        DesignSystemSectionCard(
          padding: EdgeInsets.all(tokens.spacing.step3),
          child: ValueListenableBuilder(
            valueListenable: _showAll,
            builder: (context, showAll, _) {
              final shown = showAll ? widget.all : widget.duringEvent;
              if (shown.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(tokens.spacing.step3),
                  child: Text(
                    context.messages.eventsPlacesNoneDuringEvent,
                    style: tokens.typography.styles.body.bodySmall.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                );
              }
              return MapWidget(
                locations: shown,
                // The page scrolls over the map; only a pinch is its own.
                interactionFlags:
                    InteractiveFlag.pinchZoom | InteractiveFlag.pinchMove,
              );
            },
          ),
        ),
      ],
    );
  }
}
