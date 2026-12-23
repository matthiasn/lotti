import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/relationships/ui/widgets/person_meeting_sheet.dart';
import 'package:lotti/features/time_tunnel/state/tunnel_plan_port.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/utils/consts.dart';

/// The relationships feature's meeting sheet behind `tunnelPlannerProvider`,
/// null while People is off.
TunnelPlanner? tunnelPlannerFromRelationships(Ref ref) {
  final enabled =
      ref.watch(configFlagProvider(enableRelationshipsFlag)).value ?? false;
  if (!enabled) return null;
  final db = ref.watch(journalDbProvider);
  return (context, personId) async {
    final person = await db.journalEntityById(personId);
    if (person is! RelationshipEntry || !context.mounted) return;
    await showPersonMeetingSheet(context: context, person: person);
  };
}
