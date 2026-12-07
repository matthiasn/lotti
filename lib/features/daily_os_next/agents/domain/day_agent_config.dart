/// Daily OS planning defaults included in day-agent prompts.
class DayAgentConfig {
  /// Creates a Daily OS day-agent configuration.
  const new({
    this.capacityMinutes = 480,
    this.energyBands = const ['morning', 'afternoon', 'evening'],
    this.maxRefinementRounds = 3,
  });

  /// Target planning capacity for the day.
  final int capacityMinutes;

  /// Energy bands the day agent should consider while drafting.
  final List<String> energyBands;

  /// Maximum voice-refinement rounds once refine tools are enabled.
  final int maxRefinementRounds;

  /// JSON-ready payload for prompts and diagnostics.
  Map<String, Object?> toJson() => {
    'capacityMinutes': capacityMinutes,
    'energyBands': energyBands,
    'maxRefinementRounds': maxRefinementRounds,
  };
}
