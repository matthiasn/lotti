import 'package:flutter_map/flutter_map.dart';
import 'package:lotti/classes/geolocation.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/widgets/misc/map_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Where the event happened: a map of the places its entries were recorded.
///
/// Opens on [duringEvent] alone. An entry recorded afterwards can hold the
/// user's home, so the rest of [all] shows only once they ask for it, and the
/// choice is not remembered.
class EventPlacesCard extends StatefulWidget {
  const new({required this.duringEvent, required this.all, super.key});

  final List<Geolocation> duringEvent;
  final List<Geolocation> all;

  @override
  State<EventPlacesCard> createState() => _EventPlacesCardState();
}

class _EventPlacesCardState extends State<EventPlacesCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final shown = _showAll ? widget.all : widget.duringEvent;

    return DesignSystemSectionCard(
      padding: EdgeInsets.all(tokens.spacing.step3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (shown.isEmpty)
            Padding(
              padding: EdgeInsets.all(tokens.spacing.step3),
              child: Text(
                messages.eventsPlacesNoneDuringEvent,
                style: tokens.typography.styles.body.bodySmall.copyWith(
                  color: tokens.colors.text.mediumEmphasis,
                ),
              ),
            )
          else
            MapWidget(
              locations: shown,
              // The page scrolls over the map; only a pinch is the map's own.
              interactionFlags:
                  InteractiveFlag.pinchZoom | InteractiveFlag.pinchMove,
            ),
          Padding(
            padding: EdgeInsets.all(tokens.spacing.step3),
            child: DesignSystemToggle(
              value: _showAll,
              label: messages.eventsPlacesShowAll,
              onChanged: (value) => setState(() => _showAll = value),
            ),
          ),
        ],
      ),
    );
  }
}
