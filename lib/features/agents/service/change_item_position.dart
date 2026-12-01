import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/change_set.dart';

/// Where the item a caller saw at [seenIndex] of [seen] sits in [current],
/// the same set read again: still [seenIndex] while that index holds the same
/// proposal, otherwise wherever a merge moved it, or -1 when no item of
/// [current] is that proposal.
///
/// A decision names an item by its index, and a merge of two versions that
/// appended different items at one position moves one of them and every
/// item after it (ADR 0177). Taken at the index alone, a tap on the card the
/// user saw would confirm whatever proposal sits there now.
///
/// An index [seen] does not hold is returned as it is, for the caller's own
/// range check.
int currentIndexOf(
  ChangeSetEntity seen,
  int seenIndex,
  ChangeSetEntity current,
) {
  if (seenIndex < 0 || seenIndex >= seen.items.length) return seenIndex;
  final identity = seen.items[seenIndex].identityKey(seenIndex);
  if (seenIndex < current.items.length &&
      current.items[seenIndex].identityKey(seenIndex) == identity) {
    return seenIndex;
  }
  for (final (index, item) in current.items.indexed) {
    if (item.identityKey(index) == identity) return index;
  }
  return -1;
}
