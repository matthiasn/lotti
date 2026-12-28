import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The ids of the plan cards the user folded with "Keep as draft": still
/// waiting, just out of the way. For this session only — nothing about the
/// draft itself changes.
final keptPlanCardsProvider = NotifierProvider<KeptPlanCards, Set<String>>(
  KeptPlanCards.new,
  name: 'keptPlanCardsProvider',
);

class KeptPlanCards extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void keep(String id) => state = {...state, id};

  void review(String id) => state = {...state}..remove(id);
}
