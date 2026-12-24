import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/database/state/config_flag_provider.dart';
import 'package:lotti/features/companion/model/companion_customization.dart';
import 'package:lotti/features/companion/model/companion_look.dart';
import 'package:lotti/features/companion/model/companion_parts.dart';
import 'package:lotti/features/companion/state/companion_customization_controller.dart';
import 'package:lotti/features/companion/state/companion_look_controller.dart';
import 'package:lotti/features/companion/state/spoken_track.dart';
import 'package:lotti/features/tts/state/tts_engine_provider.dart';
import 'package:lotti/utils/consts.dart';

import '../tts/test_utils.dart';

/// Pins what she wears in a test: the session's [outfit], drawn at random in
/// the app, and her [customization], loaded from the settings database in
/// the app — so a test neither draws nor reads storage.
List<Override> companionLookOverrides({
  CompanionLook outfit = CompanionLook.grandma,
  CompanionCustomization customization = const CompanionCustomization(),
}) => [
  companionOutfitProvider.overrideWithBuild((ref, notifier) => outfit),
  companionCustomizationProvider.overrideWithBuild(
    (ref, notifier) => customization,
  ),
];

/// What the app ships with: the companion and Read aloud both on, a voice on
/// the device, and her everyday look, with nothing read from storage.
List<Override> companionVoiceOverrides({
  bool companion = true,
  bool ttsSupported = true,
}) => [
  configFlagProvider(
    enableCompanionFlag,
  ).overrideWith((ref) => Stream.value(companion)),
  configFlagProvider(
    enableAiSummaryTtsFlag,
  ).overrideWith((ref) => Stream.value(true)),
  ttsEngineProvider.overrideWithValue(FakeTtsEngine(supported: ttsSupported)),
  spokenTrackLoaderProvider.overrideWithValue(
    (clip, text) async => throw StateError('no voice in tests'),
  ),
  ...companionLookOverrides(),
];

/// Lotti as a social clip draws her (`tools/social_clips`): the pitch videos'
/// outfit and their blue eyes, so the one in the app is the one who narrates.
List<Override> clipCompanionOverrides() => companionLookOverrides(
  customization: const CompanionCustomization(
    eyeColour: CompanionEyeColour.blue,
  ),
);
