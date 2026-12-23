import 'package:lotti/classes/entity_definitions.dart';

/// A habit as the habits page would hold it.
HabitDefinition goalTestHabit(
  String id,
  String name, {
  bool active = true,
  bool private = false,
  bool isMedicine = false,
  String? goalAgentId,
  AutoCompleteRule? autoCompleteRule,
}) => HabitDefinition(
  id: id,
  name: name,
  description: '',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  habitSchedule: const HabitSchedule.daily(requiredCompletions: 1),
  vectorClock: null,
  active: active,
  private: private,
  isMedicine: isMedicine,
  goalAgentId: goalAgentId,
  autoCompleteRule: autoCompleteRule,
);
