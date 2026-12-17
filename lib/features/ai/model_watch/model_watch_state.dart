import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// One model a watched provider has listed, and when this device first saw it.
class WatchedModel extends Equatable {
  const new({
    required this.id,
    required this.name,
    required this.firstSeenAt,
    this.isNew = false,
  });

  /// Reads a stored model, or null when the entry is not one.
  static WatchedModel? fromJson(String id, Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final name = json['name'];
    final firstSeenAt = DateTime.tryParse('${json['firstSeenAt']}');
    if (name is! String || firstSeenAt == null) return null;
    return WatchedModel(
      id: id,
      name: name,
      firstSeenAt: firstSeenAt,
      isNew: json['isNew'] == true,
    );
  }

  /// The provider's own id for the model.
  final String id;

  /// The display name the catalog gave it when it was last listed.
  final String name;

  final DateTime firstSeenAt;

  /// Listed after the first look at the provider, and not yet marked as seen.
  final bool isNew;

  WatchedModel copyWith({String? name, bool? isNew}) => WatchedModel(
    id: id,
    name: name ?? this.name,
    firstSeenAt: firstSeenAt,
    isNew: isNew ?? this.isNew,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'firstSeenAt': firstSeenAt.toIso8601String(),
    if (isNew) 'isNew': true,
  };

  @override
  List<Object?> get props => [id, name, firstSeenAt, isNew];
}

/// A model as a provider's catalog lists it: its id and display name.
typedef CatalogModel = ({String id, String name});

/// What this device knows about the models of one provider the user asked to
/// be told about. A provider that is not watched has no such record.
class ProviderModelWatch extends Equatable {
  const new({
    this.lastCheckedAt,
    this.source,
    this.models = const {},
  });

  /// Reads a stored record, or null when the entry is not one. A model entry
  /// that cannot be read is left out, and the next check lists it again.
  static ProviderModelWatch? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final rawModels = json['models'];
    return ProviderModelWatch(
      lastCheckedAt: DateTime.tryParse('${json['lastCheckedAt']}'),
      source: switch (json['source']) {
        final String source => source,
        _ => null,
      },
      models: {
        if (rawModels is Map<String, dynamic>)
          for (final MapEntry(:key, :value) in rawModels.entries)
            key: ?WatchedModel.fromJson(key, value),
      },
    );
  }

  /// When the provider's catalog was last read successfully. Null until the
  /// first look, which records what is there without calling any of it new.
  final DateTime? lastCheckedAt;

  /// Which catalog [models] were read from — the provider's kind and
  /// endpoint. The provider keeps its id when its endpoint is edited, and
  /// what another server lists is no measure of what is new on this one.
  final String? source;

  /// Every model the provider has listed since it was watched, by id. A model
  /// the provider stops listing stays, so its return is not announced.
  final Map<String, WatchedModel> models;

  /// The models listed since the first look that have not been marked as
  /// seen, most recently seen first, then by name.
  List<WatchedModel> get newModels =>
      models.values.where((model) => model.isNew).toList()..sort((a, b) {
        final byDate = b.firstSeenAt.compareTo(a.firstSeenAt);
        return byDate != 0 ? byDate : a.name.compareTo(b.name);
      });

  /// Whether a check at [now] would come sooner than [minInterval] after the
  /// last one.
  bool checkedWithin(Duration minInterval, DateTime now) {
    final last = lastCheckedAt;
    return last != null && now.difference(last) < minInterval;
  }

  /// This record after reading [catalog] at [now] from [source].
  ///
  /// The first catalog read is the baseline: everything in it is recorded and
  /// nothing is new. After that, a model with an id not recorded before is
  /// new. A catalog read from another [source] than the one recorded is a
  /// baseline again, and replaces what the old source listed. An empty
  /// catalog says nothing — a provider that lists no models is more likely
  /// failing than empty — so it changes nothing and is not a baseline either,
  /// or the next full listing would be all new.
  ProviderModelWatch recordCatalog(
    List<CatalogModel> catalog,
    DateTime now, {
    String? source,
  }) {
    if (catalog.isEmpty) return this;
    final moved =
        source != null && this.source != null && source != this.source;
    final baseline = lastCheckedAt == null || moved;
    final next = moved ? <String, WatchedModel>{} : Map.of(models);
    for (final model in catalog) {
      final known = next[model.id];
      next[model.id] =
          known?.copyWith(name: model.name) ??
          WatchedModel(
            id: model.id,
            name: model.name,
            firstSeenAt: now,
            isNew: !baseline,
          );
    }
    return ProviderModelWatch(
      lastCheckedAt: now,
      source: source ?? this.source,
      models: next,
    );
  }

  /// This record with nothing new in it.
  ProviderModelWatch markSeen() => ProviderModelWatch(
    lastCheckedAt: lastCheckedAt,
    source: source,
    models: {
      for (final model in models.values) model.id: model.copyWith(isNew: false),
    },
  );

  Map<String, dynamic> toJson() => {
    if (lastCheckedAt != null)
      'lastCheckedAt': lastCheckedAt!.toIso8601String(),
    'source': ?source,
    'models': {
      for (final model in models.values) model.id: model.toJson(),
    },
  };

  @override
  List<Object?> get props => [lastCheckedAt, source, models];
}

/// The watched providers of this device, by provider id.
typedef ModelWatchState = Map<String, ProviderModelWatch>;

/// Whether [a] and [b] hold the same records.
bool modelWatchStatesEqual(ModelWatchState a, ModelWatchState b) =>
    const MapEquality<String, ProviderModelWatch>().equals(a, b);

/// The stored form of [state].
String encodeModelWatchState(ModelWatchState state) => jsonEncode({
  for (final MapEntry(:key, :value) in state.entries) key: value.toJson(),
});

/// Reads what [encodeModelWatchState] wrote. Anything else — nothing stored,
/// text that is not JSON, a record of another shape — reads as nothing
/// watched: the cost is one switch to turn on again, never a crash at start.
ModelWatchState decodeModelWatchState(String? stored) {
  if (stored == null) return const {};
  final Object? json;
  try {
    json = jsonDecode(stored);
  } on FormatException {
    return const {};
  }
  if (json is! Map<String, dynamic>) return const {};
  return {
    for (final MapEntry(:key, :value) in json.entries)
      key: ?ProviderModelWatch.fromJson(value),
  };
}
