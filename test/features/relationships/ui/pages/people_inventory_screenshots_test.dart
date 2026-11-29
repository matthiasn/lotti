/// Design-handover inventory capture for the People (relationships) feature.
///
/// Renders every People surface the app actually ships — the list and its
/// bands, the person page in each of its shapes, all six agent-card faces,
/// the check-in sheet, the person form, contact import, the agent chat, and
/// the persona-avatar palette the feature draws identity from — and writes
/// one PNG per state. The point is a complete visual inventory to hand to a
/// designer, so states nothing else screenshots (the six agent faces, the
/// avatar palette, the row pill kinds) are captured deliberately rather than
/// as a side effect of photographing a page.
///
/// This is **not** part of the localized manual catalog: it is not in
/// `manual_screenshots_locale`, has no case IDs, and publishes nothing. It
/// exists so the inventory can be regenerated, and so the "after" half of a
/// People redesign's before/after pair comes from the same fixtures as the
/// "before" half.
///
/// Opt in with an external output directory — nothing runs otherwise:
/// `make people_inventory_screenshots` or
/// `LOTTI_SCREENSHOT_DIR=/tmp/people fvm flutter test \
///   test/features/relationships/ui/pages/people_inventory_screenshots_test.dart`
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lotti/classes/agents/agent_constants.dart';
import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_enums.dart';
import 'package:lotti/classes/agents/change_set.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/ai_response_type.dart';
import 'package:lotti/classes/check_in_data.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/entry_link.dart';
import 'package:lotti/classes/entry_text.dart';
import 'package:lotti/classes/event_data.dart';
import 'package:lotti/classes/event_status.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/nudge_models.dart';
import 'package:lotti/classes/relationship_data.dart';
import 'package:lotti/classes/task.dart';
import 'package:lotti/database/database.dart';
import 'package:lotti/features/agents/model/agent_report_provenance.dart';
import 'package:lotti/features/agents/model/agent_token_usage.dart';
import 'package:lotti/features/agents/state/agent_chat_projection.dart';
import 'package:lotti/features/agents/state/agent_providers.dart';
import 'package:lotti/features/agents/state/agent_query_providers.dart';
import 'package:lotti/features/agents/state/task_agent_model_providers.dart';
import 'package:lotti/features/agents/state/unified_suggestion_providers.dart';
import 'package:lotti/features/agents/ui/ai_summary_card/proposal_row_part.dart';
import 'package:lotti/features/ai/model/resolved_profile.dart';
import 'package:lotti/features/demo/media/demo_media_asset.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/chips/ds_pill.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/journal/repository/clipboard_images.dart';
import 'package:lotti/features/journal/state/linked_ai_responses_controller.dart';
import 'package:lotti/features/journal/state/linked_entries_controller.dart';
import 'package:lotti/features/journal/ui/widgets/journal_image_resolver.dart';
import 'package:lotti/features/keyboard/ui/app_command_host.dart';
import 'package:lotti/features/nudges/model/nudge_banner_entry.dart';
import 'package:lotti/features/nudges/model/nudge_entity_view.dart';
import 'package:lotti/features/relationships/model/imported_contact.dart';
import 'package:lotti/features/relationships/model/relationship_health_metrics.dart';
import 'package:lotti/features/relationships/repository/relationship_repository.dart';
import 'package:lotti/features/relationships/service/check_in_transcription_service.dart';
import 'package:lotti/features/relationships/service/contact_launcher.dart';
import 'package:lotti/features/relationships/service/contacts_service.dart';
import 'package:lotti/features/relationships/service/pending_interaction_store.dart';
import 'package:lotti/features/relationships/service/person_capture_sort_tool.dart';
import 'package:lotti/features/relationships/service/person_capture_sorter.dart';
import 'package:lotti/features/relationships/state/contact_import_controller.dart';
import 'package:lotti/features/relationships/state/person_capture_providers.dart';
import 'package:lotti/features/relationships/state/relationship_agent_providers.dart';
import 'package:lotti/features/relationships/state/relationship_nudge_providers.dart';
import 'package:lotti/features/relationships/state/relationship_proposal_providers.dart';
import 'package:lotti/features/relationships/ui/pages/contact_import_page.dart';
import 'package:lotti/features/relationships/ui/pages/relationship_details_page.dart';
import 'package:lotti/features/relationships/ui/pages/relationship_editor_page.dart';
import 'package:lotti/features/relationships/ui/pages/relationships_page.dart';
import 'package:lotti/features/relationships/ui/shared/persona_avatar.dart';
import 'package:lotti/features/relationships/ui/widgets/avatar_crop_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/check_in_detail_view.dart';
import 'package:lotti/features/relationships/ui/widgets/people_list_row.dart';
import 'package:lotti/features/relationships/ui/widgets/person_avatar_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_capture_sheet.dart';
import 'package:lotti/features/relationships/ui/widgets/person_header.dart';
import 'package:lotti/features/relationships/ui/widgets/post_interaction_prompt.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_briefing_card.dart';
import 'package:lotti/features/relationships/ui/widgets/relationship_chat_pane.dart';
import 'package:lotti/features/relationships/util/contact_channel_uri.dart';
import 'package:lotti/features/speech/state/recorder_controller.dart';
import 'package:lotti/features/speech/ui/widgets/recording/recording_controls.dart';
import 'package:lotti/features/user_activity/state/user_activity_service.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/logic/persistence_logic.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/editor_state_service.dart';
import 'package:lotti/services/entities_cache_service.dart';
import 'package:lotti/services/link_service.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/services/time_service.dart';
import 'package:lotti/themes/legacy_material_bridge.dart';
import 'package:lotti/utils/entry_utils.dart';
import 'package:lotti/utils/image_utils.dart';
import 'package:lotti/utils/thumbhash.dart';
import 'package:lotti/widgets/media/thumb_hash_image.dart';
import 'package:lotti/widgets/nav_bar/mobile_navigation_launcher.dart';
import 'package:lotti/widgets/transcript/recording_transcript.dart';
import 'package:lotti/widgets/transcript/transcript_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:openai_dart/openai_dart.dart'
    show
        ChatCompletionMessageFunctionCall,
        ChatCompletionMessageToolCall,
        ChatCompletionMessageToolCallType;

import '../../../../helpers/fake_entry_controller.dart';
import '../../../../helpers/fallbacks.dart';
import '../../../../helpers/journal_image_fixtures.dart';
import '../../../../helpers/manual_demo_world.dart';
import '../../../../helpers/service_overrides.dart';
import '../../../../helpers/thumb_hash_fixtures.dart';
import '../../../../mocks/mocks.dart';
import '../../../../test_data/test_data.dart';
import '../../../../widget_test_utils.dart';
import '../../../agents/test_data/ai_config_factories.dart';
import '../../../agents/test_data/change_set_factories.dart';
import '../../../agents/test_data/entity_factories.dart';
import '../../../categories/test_utils.dart';
import '../../../daily_os_next/screenshot_harness.dart';
import '../../helpers/check_in_speech_fakes.dart';
import '../../helpers/person_timeline_fakes.dart';

const _subdir = 'people';

const _pipId = 'person-pip';
const _skuaId = 'person-skua';
const _tillyId = 'person-tilly';
const _moId = 'person-mo';
const _hanaId = 'person-hana';
const _categoryId = 'penguin-operations';

/// The three sizes the feature draws an avatar at: the People row's default,
/// the import review (`step9`) and the person hero (`step11`).
final List<double> _avatarSizes = [
  40,
  dsTokensDark.spacing.step9,
  dsTokensDark.spacing.step11,
];

/// The labels of the choice pills currently drawn as selected.
List<String?> _selectedPillLabels(WidgetTester tester) => tester
    .widgetList<DsPill>(find.byType(DsPill))
    .where((pill) => pill.selected)
    .map((pill) => pill.label)
    .toList();

/// Every photograph on screen has painted: each `Image` over a `ResizeImage`
/// — the file decode behind a face or a banner, never the ThumbHash stand-in
/// — holds a frame. A face whose decode the warm-up missed renders as a
/// hollow ring, which passes every presence check and would land in a
/// capture as if the feature were broken; this is what catches it.
void expectPhotosDrawn(WidgetTester tester) {
  final frames = tester
      .widgetList<RawImage>(
        find.descendant(
          of: find.byWidgetPredicate(
            (widget) => widget is Image && widget.image is ResizeImage,
          ),
          matching: find.byType(RawImage),
        ),
      )
      .toList(growable: false);
  expect(frames, isNotEmpty, reason: 'the surface draws at least one photo');
  expect(
    frames.map((raw) => raw.image),
    everyElement(isNotNull),
    reason:
        'a photograph missed the warm-up and would render as a hollow ring '
        '— warm the key AvatarCropPicture.decodeBound gives its slot',
  );
}

/// The three shapes a photograph can be in on a device, one person each:
/// Pip's has landed, Skua's is still syncing but carries a ThumbHash, and
/// Tilly's is known by id alone. Hana and Mo have none, which is the
/// expected steady state for most people, not a placeholder.
final JournalImage _pipPhoto = buildJournalImage(
  id: 'image-pip',
  imageFile: 'pip.png',
);

/// Pip's banner: a landscape photograph of its own, so the strip's edges are
/// straight. The avatar placeholder is a circle with transparent corners —
/// right inside a ring, wrong as a banner, where the hero's full-height
/// strip would show its curvature at the bottom corners.
final JournalImage _pipBanner = buildJournalImage(
  id: 'image-pip-banner',
  imageFile: 'pip-banner.png',
);
final JournalImage _skuaArriving = buildJournalImage(
  id: 'image-skua',
  imageFile: 'skua.webp',
  thumbHash: sampleThumbHash,
);
final JournalImage _tillyPending = buildJournalImage(
  id: 'image-tilly',
  imageFile: 'tilly.webp',
);

/// A real, decodable picture for the one avatar that has its file: the
/// design system's own placeholder — a cartoon, not a person.
final List<int> _fixturePngBytes = File(
  'assets/design_system/avatar_placeholder.png',
).readAsBytesSync();

/// A real landscape photograph for the banner: the penguin demo world's
/// habitat cover, fetched from R2 the way the manual capture suites fetch
/// theirs and transcoded to PNG so the headless engine decodes it
/// deterministically. Fetched once per process, in `setUpAll`, on the real
/// event loop.
late final Uint8List _bannerPngBytes;

Future<Uint8List> _fetchBannerPng() async {
  final asset = demoMediaAssets.firstWhere(
    (asset) => asset.fileName == 'manual_task_cover_habitat.webp',
  );
  final codec = await ui.instantiateImageCodec(
    await downloadManualDemoMedia(asset.uri),
  );
  final frame = await codec.getNextFrame();
  final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  frame.image.dispose();
  codec.dispose();
  return png!.buffer.asUint8List();
}

/// A Thursday afternoon. Every cadence pill, "last spoke" line and relative
/// timestamp in the capture is read against this instant, so the inventory is
/// byte-stable across runs and days.
final _now = DateTime(2026, 8, 13, 14, 5);

/// The channels Pip carries — a mobile number and an email, so the Reach card
/// and the action bar both have something real to render.
const _pipMobile = ContactChannel(
  type: ContactChannelType.mobile,
  value: '+15550100123',
  label: 'Mobile',
);
const _pipEmail = ContactChannel(
  type: ContactChannelType.email,
  value: 'pip@frostbeak.example',
  label: 'Work',
);

/// A launcher that reports what the *phone* can do, so the action bar renders
/// its call control instead of resolving to nothing.
class _CapturingContactLauncher implements ContactLauncher {
  @override
  Future<bool> canLaunch(ContactChannel channel, ContactAction action) async =>
      contactChannelUri(channel, action) != null;

  @override
  Future<bool> launch(ContactChannel channel, ContactAction action) async =>
      true;
}

/// The device-local post-call marker, seeded for the one capture that shows
/// the offer and empty for every other.
class _StubPendingInteractionStore implements PendingInteractionStore {
  _StubPendingInteractionStore([this._pending]);

  final PendingInteraction? _pending;

  @override
  Future<void> remember({
    required String relationshipId,
    required CheckInInteractionType interactionType,
  }) async {}

  @override
  Future<PendingInteraction?> read() async => _pending;

  @override
  Future<void> put(PendingInteraction p) async {}

  @override
  Future<void> clear() async {}
}

/// An address book with a handful of penguins in it, for the import capture.
class _StubContactsService implements ContactsService {
  _StubContactsService(this.contacts);

  final List<ImportedContact> contacts;

  @override
  bool get isSupported => true;

  @override
  Future<ContactsAccess> requestReadAccess() async => ContactsAccess.granted;

  @override
  Future<List<ImportedContact>> readAll() async => contacts;

  @override
  Future<ImportedContact?> pickSingle() async => null;

  @override
  Future<ImportedContact?> readById(String id) async => null;

  @override
  Future<void> openSystemSettings() async {}
}

/// Opens a modal on a bare host, so a sheet can be captured in the same shell
/// the app opens it in rather than as a detached widget.
/// Serves fixed linked responses: the summary a capture's sort wrote.
class _FixedResponses extends LinkedAiResponsesController {
  _FixedResponses(super.entryId, this.responses);

  final List<AiResponseEntry> responses;

  @override
  Future<List<AiResponseEntry>> build() async => responses;
}

/// Pushes the person editor page — the route `/people/new` and
/// `/people/<id>/edit` render — over the host.
Future<void> _pushEditor(BuildContext context, String? relationshipId) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RelationshipEditorPage(relationshipId: relationshipId),
      ),
    );

class _ModalHost extends StatelessWidget {
  const _ModalHost({required this.open});

  final Future<void> Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(
        key: const ValueKey('open-modal'),
        onPressed: () => open(context),
        child: const Text('Open'),
      ),
    ),
  );
}

/// What the shell is pumped under. Its `devicePixelRatio` is the one the
/// avatar reads when it caps its decode, so the warm-up must use it too — not
/// the view's — or the cache keys will not match.
MediaQueryData _mediaQueryFor(
  ScreenshotDevice device, {
  TextScaler textScaler = TextScaler.noScaling,
}) => MediaQueryData(size: device.size, textScaler: textScaler);

/// The app shell every capture is rendered inside — the production theme,
/// the production localization delegates and the keyboard command host, so
/// the pixels are the ones the app draws rather than a bare `MaterialApp`'s.
Widget _app({
  required Widget home,
  required Brightness brightness,
  required ScreenshotDevice device,
  required List<Override> overrides,
  required TargetPlatform platform,
  TextScaler textScaler = TextScaler.noScaling,
  Locale? locale,
}) => RepaintBoundary(
  key: screenshotBoundaryKey,
  child: ProviderScope(
    overrides: withServiceOverrides(overrides),
    child: MediaQuery(
      data: _mediaQueryFor(device, textScaler: textScaler),
      child: MaterialApp(
        builder: LegacyMaterialBridge.builder,
        debugShowCheckedModeBanner: false,
        // The platform the capture claims, in the theme as well as the
        // command host: text fields pick their selection controls from it,
        // and the test host's default would put a phone's drag handle on a
        // desktop dialog.
        theme:
            (brightness == Brightness.dark
                    ? DesignSystemTheme.dark()
                    : DesignSystemTheme.light())
                .copyWith(platform: platform),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale ?? manualScreenshotLocale,
        home: AppCommandHost(
          handlers: const {},
          platform: platform,
          child: Material(type: MaterialType.transparency, child: home),
        ),
      ),
    ),
  ),
);

void main() {
  if (!screenshotCaptureEnabled) {
    test(
      'people inventory screenshot harness (opt-in)',
      () {},
      skip: 'Set LOTTI_SCREENSHOT_DIR to capture the People inventory.',
    );
    return;
  }

  setUpAll(() async {
    registerAllFallbackValues();
    await loadScreenshotFonts();
  });

  final agentId = relationshipAgentIdFor(_pipId);

  late MockRelationshipRepository repository;
  late MockRelationshipAgentService agentService;
  late MockRelationshipReminderService reminders;
  late MockNavService navService;
  late ValueNotifier<String?> selectedRelationshipId;
  late ValueNotifier<bool> chatOpen;
  late ValueNotifier<String?> openCheckInId;

  Metadata meta(String id, {DateTime? at, Duration? length}) {
    final from = at ?? _now;
    return Metadata(
      id: id,
      createdAt: from,
      updatedAt: from,
      dateFrom: from,
      dateTo: from.add(length ?? Duration.zero),
      categoryId: _categoryId,
    );
  }

  RelationshipEntry person(
    String id, {
    required String title,
    String? nickname,
    bool important = false,
    int? cadenceDays,
    List<ContactChannel> channels = const [],
    String? avatarImageId,
    AvatarCrop? avatarCrop,
    String? bannerImageId,
  }) => RelationshipEntry(
    meta: meta(id, at: DateTime(2026, 3, 2)),
    data: RelationshipData(
      title: title,
      nickname: nickname,
      important: important,
      checkInCadenceDays: cadenceDays,
      contactChannels: channels,
      avatarImageId: avatarImageId,
      avatarCrop: avatarCrop,
      bannerImageId: bannerImageId,
      status: RelationshipStatus.active(
        id: 'status-$id',
        createdAt: DateTime(2026, 3, 2),
        utcOffset: 0,
      ),
    ),
  );

  CheckInEntry checkIn(
    String id, {
    required String relationshipId,
    required DateTime at,
    CheckInInteractionType type = CheckInInteractionType.call,
    CheckInSentiment? sentiment,
    List<String> topics = const [],
    String? narrative,
    String? payAttentionTo,
    String? avoid,
    Duration length = Duration.zero,
  }) => CheckInEntry(
    meta: meta(id, at: at, length: length),
    data: CheckInData(
      relationshipId: relationshipId,
      interactionType: type,
      sentiment: sentiment,
      topics: topics,
      payAttentionTo: payAttentionTo,
      avoid: avoid,
    ),
    entryText: narrative == null ? null : EntryText(plainText: narrative),
  );

  Task task(
    String id,
    String title, {
    TaskStatus? status,
    DateTime? due,
  }) =>
      JournalEntity.task(
            meta: meta(id),
            data: TaskData(
              status:
                  status ??
                  TaskStatus.open(
                    id: 'ts-$id',
                    createdAt: _now,
                    utcOffset: 0,
                  ),
              dateFrom: _now,
              dateTo: _now,
              statusHistory: const [],
              title: title,
              due: due,
            ),
          )
          as Task;

  // Pip is the person every detail capture is about: enrolled, weekly, and
  // twelve days since the last call — five days over, so the header, the
  // agent card and the list row all have a lapsed cadence to render.
  final pip = person(
    _pipId,
    title: 'Commander Pip Frostbeak',
    nickname: 'Pip',
    important: true,
    cadenceDays: 7,
    channels: const [_pipMobile, _pipEmail],
    avatarImageId: _pipPhoto.id,
    avatarCrop: const AvatarCrop(y: 0.35, scale: 1.4),
    bannerImageId: _pipBanner.id,
  );
  final pipCheckIns = [
    checkIn(
      'check-pip-3',
      relationshipId: _pipId,
      at: DateTime(2026, 8, 1, 12, 44),
      sentiment: CheckInSentiment.good,
      topics: const ['launch window', 'krill logistics'],
      narrative:
          'Walked through the launch window slipping a week. Pip is calm '
          'about it but wants the krill contract signed before the freeze.',
      payAttentionTo: 'The krill contract deadline on the 28th.',
      avoid: 'Re-litigating the pad-3 decision.',
      length: const Duration(minutes: 11),
    ),
    checkIn(
      'check-pip-2',
      relationshipId: _pipId,
      at: DateTime(2026, 7, 24, 9, 15),
      type: CheckInInteractionType.inPerson,
      sentiment: CheckInSentiment.delightful,
      topics: const ['ice garden'],
      narrative: 'Toured the ice garden. Best mood in months.',
      length: const Duration(hours: 1, minutes: 30),
    ),
    checkIn(
      'check-pip-1',
      relationshipId: _pipId,
      at: DateTime(2026, 7, 11, 18, 2),
      type: CheckInInteractionType.message,
      sentiment: CheckInSentiment.neutral,
      length: const Duration(minutes: 4),
    ),
  ];
  // What the check-ins hold (ADR 0062): the launch call's recording and the
  // correction logged against it, the ice-garden photo, and a message whose
  // dictation is still being transcribed.
  final pipTake = testAudioEntry.copyWith(
    meta: testAudioEntry.meta.copyWith(
      id: 'take-pip-3',
      dateFrom: DateTime(2026, 8, 1, 12, 58),
      dateTo: DateTime(2026, 8, 1, 12, 59),
    ),
    data: testAudioEntry.data.copyWith(
      duration: const Duration(seconds: 42),
    ),
    entryText: const EntryText(
      plainText:
          'Pip asked me to send the krill contract draft tonight. Wanja '
          'reviews it on Friday.',
    ),
  );
  final pipCorrection = JournalEntity.journalEntry(
    meta: Metadata(
      id: 'note-pip-3',
      createdAt: DateTime(2026, 8, 1, 13, 5),
      updatedAt: DateTime(2026, 8, 1, 13, 5),
      dateFrom: DateTime(2026, 8, 1, 13, 5),
      dateTo: DateTime(2026, 8, 1, 13, 5),
    ),
    entryText: entryTextFromPlain(
      'Correction: it is Wanja, not Vanja, who reviews it.',
    ),
  );
  final pipPendingTake = testAudioEntry.copyWith(
    meta: testAudioEntry.meta.copyWith(
      id: 'take-pip-1',
      dateFrom: DateTime(2026, 7, 11, 18, 6),
      dateTo: DateTime(2026, 7, 11, 18, 7),
    ),
    data: testAudioEntry.data.copyWith(
      duration: const Duration(seconds: 18),
    ),
    entryText: null,
  );
  final pipCheckInEntries = <String, List<JournalEntity>>{
    'check-pip-3': [pipTake, pipCorrection],
    'check-pip-2': [_pipBanner],
    'check-pip-1': [pipPendingTake],
  };
  final pipTasks = [
    task(
      'task-krill',
      'Send Pip the krill contract draft',
      due: DateTime(2026, 8, 28),
    ),
    task(
      'task-pad',
      'Book the pad-3 walkthrough',
      status: TaskStatus.done(id: 'ts-done', createdAt: _now, utcOffset: 0),
    ),
  ];

  // Pip's timeline beyond check-ins and tasks (ADR 0138): two notes pinned
  // under About, a loose note, a voice note, a day's photos, and the coffee
  // planned for Sunday.
  Metadata timelineMeta(String id, DateTime at, {bool pinned = false}) =>
      Metadata(
        id: id,
        createdAt: at,
        updatedAt: at,
        dateFrom: at,
        dateTo: at,
        categoryId: _categoryId,
        starred: pinned,
      );
  final pipTimeline = <JournalEntity>[
    JournalEntity.journalEntry(
      meta: timelineMeta('pip-about-met', DateTime(2025, 3, 2), pinned: true),
      entryText: const EntryText(
        plainText:
            'Met at the ice summit on station 3. Runs the launch crew and '
            'hates calls before ten.',
      ),
    ),
    JournalEntity.journalEntry(
      meta: timelineMeta('pip-about-gift', DateTime(2026, 6, 4), pinned: true),
      entryText: const EntryText(
        plainText: 'Gift idea: a thermal scarf in launch-crew teal.',
      ),
    ),
    JournalEntity.journalEntry(
      meta: timelineMeta('pip-note-sled', DateTime(2026, 8, 11, 8, 30)),
      entryText: const EntryText(
        plainText: "Ask how Tilly's sled race went — Pip was coaching.",
      ),
    ),
    testAudioEntry.copyWith(
      meta: timelineMeta('pip-voice-note', DateTime(2026, 8, 12, 19, 10)),
      data: testAudioEntry.data.copyWith(
        duration: const Duration(minutes: 1, seconds: 4),
      ),
      entryText: const EntryText(
        plainText:
            'Pip mentioned the crew wants a proper send-off after the '
            'launch. Worth offering to organise it. They were thinking of '
            'the ice garden, maybe the Saturday after, with the whole pad-3 '
            'crew and the families. Pip would like a short speech but does '
            'not want to give it. Ask Skua whether the hangar is free that '
            'evening, and whether we can borrow the long tables again.',
      ),
    ),
    buildJournalImage(
      id: 'pip-photo-garden-1',
      imageFile: 'pip-banner.png',
    ).copyWith(
      meta: timelineMeta('pip-photo-garden-1', DateTime(2026, 7, 24, 10)),
    ),
    buildJournalImage(
      id: 'pip-photo-garden-2',
      imageFile: 'pip.png',
    ).copyWith(
      meta: timelineMeta('pip-photo-garden-2', DateTime(2026, 7, 24, 11)),
    ),
    JournalEntity.event(
      meta: timelineMeta(
        'pip-coffee',
        DateTime(2026, 8, 16, 15),
      ).copyWith(dateTo: DateTime(2026, 8, 16, 17)),
      data: const EventData(
        title: 'Coffee at the ice garden',
        stars: 0,
        status: EventStatus.planned,
      ),
    ),
  ];

  final skua = person(
    _skuaId,
    title: 'Dr. Skua Brightwing',
    nickname: 'Skua',
    important: true,
    cadenceDays: 14,
    avatarImageId: _skuaArriving.id,
  );
  final tilly = person(
    _tillyId,
    title: 'Tilly Snowdrift',
    important: true,
    cadenceDays: 30,
    avatarImageId: _tillyPending.id,
  );
  final mo = person(_moId, title: 'Mo Krillson', nickname: 'Mo');
  final hana = person(_hanaId, title: 'Hana Iceberg');

  final listItems = <RelationshipListItem>[
    (relationship: pip, lastCheckIn: pipCheckIns.first),
    (
      relationship: tilly,
      lastCheckIn: checkIn(
        'check-tilly',
        relationshipId: _tillyId,
        at: DateTime(2026, 7, 20, 16, 30),
        type: CheckInInteractionType.videoCall,
      ),
    ),
    (
      relationship: skua,
      lastCheckIn: checkIn(
        'check-skua',
        relationshipId: _skuaId,
        at: DateTime(2026, 8, 12, 19, 5),
        type: CheckInInteractionType.inPerson,
      ),
    ),
    (
      relationship: mo,
      lastCheckIn: checkIn(
        'check-mo',
        relationshipId: _moId,
        at: DateTime(2026, 6, 2, 11),
        type: CheckInInteractionType.message,
      ),
    ),
    (relationship: hana, lastCheckIn: null),
  ];

  AgentReportEntity briefing({DateTime? createdAt, String band = 'thriving'}) =>
      AgentDomainEntity.agentReport(
            id: 'report-pip',
            agentId: agentId,
            scope: AgentReportScopes.current,
            createdAt: createdAt ?? _now.subtract(const Duration(hours: 3)),
            vectorClock: null,
            content:
                'Pip has been steady across three check-ins. The launch '
                'slip is the live thread; the krill contract is the thing '
                'they asked you to carry.\n\n'
                '- Two calls and one visit since July.\n'
                '- Sentiment has not dipped below neutral.\n'
                '- The pad-3 decision is settled — leave it alone.',
            tldr:
                'Pip is in good spirits but the krill contract deadline is '
                'the thing to bring up.',
            provenance: {
              RelationshipReportProvenanceKeys.healthBand: band,
              RelationshipReportProvenanceKeys.healthRationale:
                  'Three check-ins in five weeks, none strained.',
            },
          )
          as AgentReportEntity;

  ResolvedAgentSetup resolvedSetup() => ResolvedAgentSetup(
    status: AgentSetupResolutionStatus.resolved,
    profile: ResolvedProfile(
      thinkingModelId: 'claude-opus-5',
      thinkingProvider: testInferenceProvider(),
      thinkingModel: testAiModel(),
    ),
    source: AgentSetupResolutionSource.baseProfile,
    setupOrigin: AgentInferenceSetupOrigin.user,
  );

  late Directory documents;

  setUp(() async {
    documents = Directory.systemTemp.createTempSync('people_inventory_');
    repository = MockRelationshipRepository();
    agentService = MockRelationshipAgentService();
    reminders = MockRelationshipReminderService();
    selectedRelationshipId = ValueNotifier<String?>(null);
    chatOpen = ValueNotifier<bool>(false);
    openCheckInId = ValueNotifier<String?>(null);
    navService = MockNavService();

    when(() => agentService.requestBriefing(any())).thenAnswer((_) async {});
    when(
      () => agentService.handleRelationshipDeleted(any()),
    ).thenAnswer((_) async => true);
    when(() => reminders.clearFor(any())).thenAnswer((_) async {});
    when(() => navService.isDesktopMode).thenReturn(false);
    // A recording notes the page it started on.
    when(() => navService.activeRoute).thenReturn('/people');
    when(
      () => navService.activeRouteChanges,
    ).thenReturn(ValueNotifier<String>('/people'));
    when(
      () => navService.desktopSelectedRelationshipId,
    ).thenReturn(selectedRelationshipId);
    when(() => navService.desktopRelationshipChatOpen).thenReturn(chatOpen);
    when(
      () => navService.desktopRelationshipCheckInId,
    ).thenReturn(openCheckInId);

    when(
      () => repository.getRelationshipsByRecency(),
    ).thenAnswer((_) async => listItems);
    for (final entry in [pip, skua, tilly, mo, hana]) {
      when(
        () => repository.getRelationshipById(entry.id),
      ).thenAnswer((_) async => entry);
      when(
        () => repository.getCheckInsForRelationship(entry.id),
      ).thenAnswer((_) async => const []);
      when(
        () => repository.getLinkedTasks(entry.id),
      ).thenAnswer((_) async => const []);
    }
    when(
      () => repository.getCheckInsForRelationship(_pipId),
    ).thenAnswer((_) async => pipCheckIns);
    when(
      () => repository.getLinkedTasks(_pipId),
    ).thenAnswer((_) async => pipTasks);
    when(
      () => repository.getEntriesForCheckIns(any()),
    ).thenAnswer((_) async => pipCheckInEntries);
    // The detail view brings a check-in up to date with a newer entry.
    when(() => repository.touchCheckIn(any())).thenAnswer((_) async => true);
    when(
      () => repository.updateRelationship(any()),
    ).thenAnswer((_) async => true);

    final timeService = MockTimeService();
    when(timeService.getStream).thenAnswer((_) => const Stream.empty());
    await setUpTestGetIt(
      additionalSetup: () {
        final cache = MockEntitiesCacheService();
        final category = CategoryTestUtils.createTestCategory(
          id: _categoryId,
          name: 'Penguin Operations',
          color: '#3CB371',
        );
        when(() => cache.getCategoryById(_categoryId)).thenReturn(category);
        when(() => cache.getCategoryById(any())).thenReturn(category);
        when(() => cache.sortedCategories).thenReturn(<CategoryDefinition>[
          category,
        ]);
        // A check-in's comment opens in the entry editor, which asks
        // whether it holds unsaved edits.
        final editorState = MockEditorStateService();
        when(
          () => editorState.getUnsavedStream(any(), any()),
        ).thenAnswer((_) => Stream.value(false));
        getIt
          ..registerSingleton<EntitiesCacheService>(cache)
          ..registerSingleton<NavService>(navService)
          // The avatar resolves its picture through EntryController, which
          // reads the documents directory and these two services.
          ..registerSingleton<Directory>(documents)
          ..registerSingleton<EditorStateService>(editorState)
          ..registerSingleton<PersistenceLogic>(MockPersistenceLogic())
          // A check-in's entries render as the journal's entry cards, whose
          // footers read the running timer and the link service.
          ..registerSingleton<TimeService>(timeService)
          ..registerSingleton<LinkService>(MockLinkService())
          ..registerSingleton<UserActivityService>(UserActivityService());
      },
    );
    // Only Pip's files exist; Skua's and Tilly's are deliberately absent.
    createImageFile(_pipPhoto, bytes: _fixturePngBytes);
    createImageFile(_pipBanner, bytes: _bannerPngBytes);
  });

  setUpAll(() async {
    _bannerPngBytes = await _fetchBannerPng();
  });

  tearDown(() async {
    selectedRelationshipId.dispose();
    chatOpen.dispose();
    openCheckInId.dispose();
    await tearDownTestGetIt();
    try {
      documents.deleteSync(recursive: true);
    } catch (_) {}
  });

  /// Everything the person page and the agent card read, in one place: the
  /// capture varies only the few signals that decide which face is drawn.
  List<Override> personOverrides({
    AgentReportEntity? report,
    AgentStateEntity? state,
    bool running = false,
    bool modelResolved = true,
    int totalTokens = 0,
    RelationshipProposalSnapshot? proposals,
    PendingInteraction? pending,
    List<ImportedContact> contacts = const [],
    AudioRecorderController Function()? recorder,
    List<JournalEntity>? timeline,
  }) => withServiceOverrides([
    relationshipRepositoryProvider.overrideWithValue(repository),
    personTimelineOverride(entries: timeline ?? pipTimeline, personId: _pipId),
    // The check-in page's crumb reads the person's category from here, as
    // production's bootstrap wires it.
    entitiesCacheServiceProvider.overrideWithValue(
      getIt<EntitiesCacheService>(),
    ),
    // The person bar's record button watches the app-wide recorder; a
    // capture that drives a take passes its own fake.
    audioRecorderControllerProvider.overrideWith(
      recorder ?? FakeAudioRecorderController.new,
    ),
    relationshipAgentServiceProvider.overrideWithValue(agentService),
    relationshipReminderServiceProvider.overrideWithValue(reminders),
    contactLauncherProvider.overrideWithValue(_CapturingContactLauncher()),
    pendingInteractionStoreProvider.overrideWithValue(
      _StubPendingInteractionStore(pending),
    ),
    contactsServiceProvider.overrideWithValue(_StubContactsService(contacts)),
    contactRefKeyProvider.overrideWith((ref) async => 'ios:capture-host'),
    // Pip's voice note carries the summary a sort wrote for it.
    linkedAiResponsesControllerProvider('pip-voice-note').overrideWith(
      () => _FixedResponses('pip-voice-note', [
        JournalEntity.aiResponse(
              meta: Metadata(
                id: 'pip-voice-note-summary',
                createdAt: _now,
                updatedAt: _now,
                dateFrom: _now,
                dateTo: _now,
              ),
              data: const AiResponseData(
                model: 'glm-5.2',
                systemMessage: '',
                prompt: '',
                thoughts: '',
                response: 'The crew wants a send-off after the launch.',
                oneLiner: 'The crew wants a send-off after the launch.',
                type: AiResponseType.audioSummary,
              ),
            )
            as AiResponseEntry,
      ]),
    ),
    // The launch call's recording carries the one line a spoken check-in
    // gets once its words land.
    linkedAiResponsesControllerProvider('take-pip-3').overrideWith(
      () => _FixedResponses('take-pip-3', [
        JournalEntity.aiResponse(
              meta: Metadata(
                id: 'take-pip-3-summary',
                createdAt: _now,
                updatedAt: _now,
                dateFrom: _now,
                dateTo: _now,
              ),
              data: const AiResponseData(
                model: 'glm-5.2',
                systemMessage: '',
                prompt: '',
                thoughts: '',
                response:
                    'The launch slips a week; Pip wants the krill '
                    'contract signed first.',
                oneLiner:
                    'The launch slips a week; Pip wants the krill '
                    'contract signed first.',
                type: AiResponseType.audioSummary,
              ),
            )
            as AiResponseEntry,
      ]),
    ),
    agentReportProvider(agentId).overrideWith((ref) async => report),
    agentStateProvider(agentId).overrideWith((ref) async => state),
    agentIsRunningProvider(
      agentId,
    ).overrideWith((ref) => Stream.value(running)),
    agentIdentityProvider(agentId).overrideWith(
      (ref) async => makeTestIdentity(
        agentId: agentId,
        kind: AgentKinds.relationshipAgent,
        displayName: 'Commander Pip Frostbeak',
      ),
    ),
    taskAgentResolvedSetupProvider(agentId).overrideWith(
      (ref) async => modelResolved
          ? resolvedSetup()
          : const ResolvedAgentSetup(
              status: AgentSetupResolutionStatus.disabled,
            ),
    ),
    agentTokenUsageSummariesProvider(agentId).overrideWith(
      (ref) async => [
        if (totalTokens > 0)
          AgentTokenUsageSummary(
            modelId: 'claude-opus-5',
            inputTokens: totalTokens,
          ),
      ],
    ),
    taskAgentSetupOptionsProvider.overrideWith(
      (ref) async => const TaskAgentSetupOptions(
        profiles: [],
        models: [],
        providers: [],
      ),
    ),
    relationshipSuggestionListProvider(_pipId).overrideWith(
      (ref) async => proposals ?? const RelationshipProposalSnapshot.empty(),
    ),
    createEntryControllerOverride(_pipPhoto),
    createEntryControllerOverride(_pipBanner),
    createEntryControllerOverride(_skuaArriving),
    createEntryControllerOverride(_tillyPending),
  ]);

  /// Decodes Pip's photograph at every size an avatar draws it — and Skua's
  /// ThumbHash stand-in, whose raster also goes through the engine — *before*
  /// the surface is mounted.
  ///
  /// Order is the whole point. A `FileImage` decodes on real async IO, which
  /// only progresses inside `runAsync`; but once a mounted `Image` has begun
  /// resolving the provider under the test's fake-async zone, the shared
  /// cache stream's completion is bound to that zone and never fires inside
  /// a later `runAsync` — a precache attached afterwards waits forever. So
  /// the decode is done first, on a throwaway host, and the real surface
  /// then finds every key already in the image cache. The keys come from the
  /// production `cappedFileImage` at the avatar's inner (ring-less) size and
  /// this shell's pixel ratio, so they are exactly what `PersonaAvatar`
  /// builds.
  Future<void> warmAvatarDecodes(
    WidgetTester tester,
    ScreenshotDevice device,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SizedBox(key: ValueKey('precache-host'))),
    );
    final context = tester.element(find.byKey(const ValueKey('precache-host')));
    final path = getFullImagePath(_pipPhoto);
    final ring = PersonaAvatar.ringWidth(dsTokensDark);
    final devicePixelRatio = _mediaQueryFor(device).devicePixelRatio;
    await tester.runAsync(() async {
      // The banner decodes bounded to the hero's strip at rest, at the
      // shell's full width — the same key the hero builds.
      await precacheImage(
        boundedFileImage(
          getFullImagePath(_pipBanner),
          bounds: Size(
            device.size.width,
            PersonHeroAppBar.bannerStripExtent(dsTokensDark, topPadding: 0),
          ),
          devicePixelRatio: devicePixelRatio,
        ),
        context,
      );
      // The stand-in is keyed on the hash, so this is the exact entry the
      // list row's arriving avatar resolves to.
      await precacheImage(
        ThumbHashImage(ThumbHash.fromBase64(sampleThumbHash)),
        context,
      );
      // A face decodes bounded to its slot times its zoom — the default zoom
      // on the primitives surface, Pip's own everywhere Pip is drawn, and the
      // deepest zoom in the crop surface's live preview at list size.
      final zooms = <double>{1, pip.data.avatarCrop!.scale};
      for (final size in _avatarSizes) {
        for (final zoom in zooms) {
          await precacheImage(
            cappedFileImage(
              path,
              size: AvatarCropPicture.decodeBound(size - ring * 2, zoom),
              devicePixelRatio: devicePixelRatio,
            ),
            context,
          );
        }
      }
      await precacheImage(
        cappedFileImage(
          path,
          size: AvatarCropPicture.decodeBound(
            _avatarSizes.first - ring * 2,
            maxAvatarCropScale,
          ),
          devicePixelRatio: devicePixelRatio,
        ),
        context,
      );
      // The timeline's photo strip: each thumbnail at the strip's size, the
      // key `CardImageWidget` builds.
      for (final photo in pipTimeline.whereType<JournalImage>()) {
        await precacheImage(
          cappedFileImage(
            getFullImagePath(photo),
            size: dsTokensDark.spacing.step10.roundToDouble(),
            devicePixelRatio: devicePixelRatio,
          ),
          context,
        );
      }
    });
  }

  /// Warms a decode whose key depends on a laid-out size: opens the surface
  /// once to measure [measure], closes it, evicts the completer the dry run
  /// left under the fake clock, precaches [keyFor] that size on the real
  /// event loop, and leaves the surface closed for the caller to reopen.
  ///
  /// The before-mount rule the avatars follow, applied after a measurement —
  /// for the crop surface's viewport and the Photo card's banner strip, whose
  /// widths only exist once the modal has laid them out.
  Future<void> warmAfterDryRun(
    WidgetTester tester, {
    required Future<void> Function() open,
    required Future<void> Function() close,
    required Finder measure,
    required ImageProvider Function(Size) keyFor,
  }) async {
    await open();
    final size = tester.getSize(measure);
    await close();
    await tester.pumpAndSettle();
    final key = keyFor(size);
    final context = tester.element(find.byKey(const ValueKey('open-modal')));
    await tester.runAsync(() async {
      await key.evict();
      await precacheImage(key, context);
    });
  }

  /// Pumps [home] in the app shell under the fixed clock and settles it.
  Future<void> pumpSurface(
    WidgetTester tester, {
    required Widget home,
    required ScreenshotDevice device,
    required Brightness brightness,
    List<Override> overrides = const [],
    String? selectedId,
    bool desktopChat = false,
    bool settle = true,
    TextScaler textScaler = TextScaler.noScaling,
    Locale? locale,
  }) async {
    selectedRelationshipId.value = selectedId;
    chatOpen.value = desktopChat;
    when(() => navService.isDesktopMode).thenReturn(!device.isPhone);
    tester.view
      ..physicalSize = device.size * device.devicePixelRatio
      ..devicePixelRatio = device.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await warmAvatarDecodes(tester, device);

    Future<void> mount() => withClock(Clock.fixed(_now), () async {
      await tester.pumpWidget(
        _app(
          home: home,
          brightness: brightness,
          device: device,
          overrides: withServiceOverrides(overrides),
          platform: device.isPhone ? TargetPlatform.iOS : TargetPlatform.macOS,
          textScaler: textScaler,
          locale: locale,
        ),
      );
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        // A surface with a spinner on it never settles; pump it by hand.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
      }
    });
    await mount();

    // The hero keys its banner on the width it was laid out at. On a phone
    // that is the shell's, warmed above; on desktop the hero sits in the
    // detail pane, narrower than the shell, and the pane's width only exists
    // once mounted. Measure it, unmount so the fake-clock stream the miss
    // started is dropped, warm the pane-wide key on the real event loop, and
    // mount again — the after-a-dry-run rule the modals follow, for a page.
    final banner = find.byKey(const ValueKey('person-hero-banner'));
    if (banner.evaluate().isNotEmpty) {
      final width = tester.getSize(banner).width;
      if (width != device.size.width) {
        final key = boundedFileImage(
          getFullImagePath(_pipBanner),
          bounds: Size(
            width,
            PersonHeroAppBar.bannerStripExtent(dsTokensDark, topPadding: 0),
          ),
          devicePixelRatio: _mediaQueryFor(device).devicePixelRatio,
        );
        await tester.pumpWidget(
          const MaterialApp(home: SizedBox(key: ValueKey('precache-host'))),
        );
        final context = tester.element(
          find.byKey(const ValueKey('precache-host')),
        );
        await tester.runAsync(() async {
          await key.evict();
          await precacheImage(key, context);
        });
        await mount();
      }
    }
  }

  /// Opens a modal from [_ModalHost] and settles it, under the same clock.
  Future<void> openModal(WidgetTester tester) async {
    await withClock(Clock.fixed(_now), () async {
      await tester.tap(find.byKey(const ValueKey('open-modal')));
      await tester.pumpAndSettle();
    });
  }

  for (final (device, viewport) in [
    (proDevice, 'mobile'),
    (desktopDevice, 'desktop'),
  ]) {
    for (final (brightness, theme) in [
      (Brightness.dark, 'dark'),
      (Brightness.light, 'light'),
    ]) {
      // ---------------------------------------------------------------
      // The People list.
      // ---------------------------------------------------------------
      testWidgets('$viewport people list — $theme', (tester) async {
        await pumpSurface(
          tester,
          home: device.isPhone
              ? const _PeopleUnderLauncher()
              : const RelationshipsPage(),
          device: device,
          brightness: brightness,
          overrides: withServiceOverrides(personOverrides()),
        );

        expect(
          // The row name is a \`Text.rich\`: the enrolment sparkle rides
          // inside it as a \`WidgetSpan\`, so the plain text carries a
          // placeholder character and an exact match would never hit.
          find.descendant(
            of: find.byType(PeopleListRow),
            matching: find.textContaining(
              'Commander Pip Frostbeak',
              findRichText: true,
            ),
          ),
          findsOneWidget,
          reason: 'the lapsed person leads the Due band',
        );
        expect(
          find.byType(PeopleListRow),
          findsNWidgets(listItems.length),
          reason: 'every band renders its rows: due, on track, not enrolled',
        );
        expectPhotosDrawn(tester);
        await captureScreenshot(
          tester,
          'people_list_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      testWidgets('$viewport people list empty — $theme', (tester) async {
        when(
          () => repository.getRelationshipsByRecency(),
        ).thenAnswer((_) async => const []);

        await pumpSurface(
          tester,
          home: device.isPhone
              ? const _PeopleUnderLauncher()
              : const RelationshipsPage(),
          device: device,
          brightness: brightness,
          overrides: withServiceOverrides(personOverrides()),
        );

        expect(find.byType(PeopleListRow), findsNothing);
        expect(
          find.text('Add the people you want to stay close to.'),
          findsOneWidget,
          reason: "the empty state is the tab's first impression",
        );
        await captureScreenshot(
          tester,
          'people_list_empty_${viewport}_$theme',
          subdir: _subdir,
        );
      });

      // ---------------------------------------------------------------
      // The person page, with a current briefing.
      // ---------------------------------------------------------------
      testWidgets('$viewport person page — $theme', (tester) async {
        await pumpSurface(
          tester,
          home: device.isPhone
              ? const RelationshipDetailsPage(relationshipId: _pipId)
              : const RelationshipsPage(),
          device: device,
          brightness: brightness,
          selectedId: _pipId,
          overrides: personOverrides(
            report: briefing(),
            state: makeTestState(
              agentId: agentId,
              lastWakeAt: _now.subtract(const Duration(hours: 3)),
            ),
            totalTokens: 18432,
          ),
        );

        expect(find.text('Commander Pip Frostbeak'), findsWidgets);
        expect(
          find.byType(RelationshipBriefingCard),
          findsOneWidget,
          reason: 'the page leads with the agent briefing',
        );
        expectPhotosDrawn(tester);
        await captureScreenshot(
          tester,
          'person_page_${viewport}_$theme',
          subdir: _subdir,
        );
      });
    }
  }

  // -----------------------------------------------------------------
  // The person page's other shapes, phone only — the desktop split puts
  // the same page in the same column, so a second viewport would say
  // nothing new about these states.
  // -----------------------------------------------------------------
  // ADR 0063: after tapping the reminder, the page says it is paused and
  // until when.
  // -------------------------------------------------------------------
  // The list's search and failure states. Each captures before it asserts,
  // so the same case also runs against a base commit for a "before".
  // -------------------------------------------------------------------
  for (final (device, viewport) in [
    (proDevice, 'mobile'),
    (desktopDevice, 'desktop'),
  ]) {
    for (final (query, name) in [
      ('skua', 'search'),
      ('walrus', 'search_miss'),
    ]) {
      testWidgets('$viewport people list, $name — dark', (tester) async {
        await pumpSurface(
          tester,
          home: device.isPhone
              ? const _PeopleUnderLauncher()
              : const RelationshipsPage(),
          device: device,
          brightness: Brightness.dark,
          overrides: withServiceOverrides(personOverrides()),
        );
        // Typed under the suite's clock: the rebuild re-reads the date.
        await withClock(Clock.fixed(_now), () async {
          await tester.enterText(
            find.descendant(
              of: find.byKey(const ValueKey('people-search')),
              matching: find.byType(TextField),
            ),
            query,
          );
          await tester.pumpAndSettle();
        });
        await captureScreenshot(
          tester,
          'people_list_${name}_${viewport}_dark',
          subdir: _subdir,
        );
        expect(
          find.byType(PeopleListRow),
          query == 'skua' ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('$viewport people list, load failed — dark', (tester) async {
      when(
        () => repository.getRelationshipsByRecency(),
      ).thenThrow(Exception('database unavailable'));

      await pumpSurface(
        tester,
        home: device.isPhone
            ? const _PeopleUnderLauncher()
            : const RelationshipsPage(),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );
      await captureScreenshot(
        tester,
        'people_list_load_failed_${viewport}_dark',
        subdir: _subdir,
      );
      expect(find.byKey(const ValueKey('people-load-retry')), findsOneWidget);
    });
  }

  // The list at large text in German: names wrap, the state and the status
  // line take lines of their own rather than clipping.
  testWidgets('mobile people list — large text, German', (tester) async {
    await pumpSurface(
      tester,
      home: const _PeopleUnderLauncher(),
      device: proDevice,
      brightness: Brightness.dark,
      textScaler: const TextScaler.linear(1.6),
      locale: const Locale('de'),
      overrides: withServiceOverrides(personOverrides()),
    );
    await captureScreenshot(
      tester,
      'people_list_mobile_large_text_de',
      subdir: _subdir,
    );
    expect(find.byType(PeopleListRow), findsWidgets);
  });

  testWidgets('mobile person page, load failed — dark', (tester) async {
    when(
      () => repository.getRelationshipById(_pipId),
    ).thenThrow(Exception('database unavailable'));

    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: withServiceOverrides(personOverrides()),
    );
    await captureScreenshot(
      tester,
      'person_page_load_failed_mobile_dark',
      subdir: _subdir,
    );
    expect(find.byKey(const ValueKey('person-page-retry')), findsOneWidget);
  });

  testWidgets('mobile person page, reminder paused — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: [
        ...personOverrides(
          report: briefing(),
          state: makeTestState(agentId: agentId),
        ),
        pausedRelationshipReminderProvider(_pipId).overrideWith(
          (ref) async => (
            entry: (
              nudge: NudgeEntityView.of(
                AgentDomainEntity.relationshipNudge(
                  id: 'ad-pip',
                  agentId: agentId,
                  status: NudgeStatus.active,
                  brief: const NudgeBrief(
                    headline: 'Check in with Pip.',
                    tone: NudgeTone.nudge,
                    animation: NudgeBannerAnimation.steady,
                  ),
                  briefDigest: 'd',
                  createdAt: _now,
                  updatedAt: _now,
                  vectorClock: null,
                ),
              )!,
              subjectTitle: 'Commander Pip Frostbeak',
              kind: NudgeBannerKind.relationship,
              tapRoute: '/people/$_pipId',
            ),
            until: _now.add(const Duration(hours: 1)),
          ),
        ),
      ],
    );

    expect(find.byKey(const ValueKey('person-reminder-paused')), findsOne);
    await captureScreenshot(
      tester,
      'person_page_reminder_paused_mobile_dark',
      subdir: _subdir,
    );
  });

  testWidgets('mobile person page, no briefing yet — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: withServiceOverrides(personOverrides()),
    );

    expect(
      // The task card's own Update now asks for the first briefing (#5126).
      find.byKey(const ValueKey('taskAgentWakeButton')),
      findsOneWidget,
      reason: 'an enrolled person without a report is offered the first one',
    );
    await captureScreenshot(
      tester,
      'person_page_no_briefing_mobile_dark',
      subdir: _subdir,
    );
  });

  // The reminders pill's sheet: how often, and off — one tap each.
  testWidgets('mobile reminders sheet — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: withServiceOverrides(personOverrides()),
    );

    await tester.tap(find.byKey(const ValueKey('person-pill-reminders')));
    await tester.pumpAndSettle();
    // The timeline's own filter (All) is a selected pill on the page under
    // the sheet; the sheet's choice is the interval.
    expect(
      _selectedPillLabels(tester).where((label) => label != 'All'),
      ['Weekly'],
      reason: "the sheet opens on Pip's own interval",
    );
    expect(find.text('Turn reminders off'), findsOneWidget);
    await captureScreenshot(
      tester,
      'person_reminders_sheet_mobile_dark',
      subdir: _subdir,
    );
  });

  testWidgets('mobile person page, not enrolled — dark', (tester) async {
    when(
      () => repository.getRelationshipById(_moId),
    ).thenAnswer((_) async => mo);
    when(
      () => repository.getCheckInsForRelationship(_moId),
    ).thenAnswer((_) async => const []);

    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _moId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: withServiceOverrides(personOverrides()),
    );

    expect(find.text('Mo Krillson'), findsWidgets);
    expect(
      find.byKey(const ValueKey('relationship-agent-mark-important')),
      findsOneWidget,
      reason: 'the unenrolled card offers the consent switch, not AI chrome',
    );
    await captureScreenshot(
      tester,
      'person_page_not_enrolled_mobile_dark',
      subdir: _subdir,
    );
  });

  Future<void> scrollToRow(WidgetTester tester, String id) async {
    final row = find.byKey(ValueKey('person-timeline-row-$id'));
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(row), alignment: 0.15);
    await tester.pumpAndSettle();
  }

  // The timeline is the page (ADR 0138): what is ahead, then today, this
  // week and the months before, on one rail.
  for (final (name, rowId) in [
    ('person_timeline_mobile_dark', 'task-krill'),
    ('person_timeline_older_mobile_dark', 'check-pip-3'),
  ]) {
    testWidgets('mobile person page, the timeline at $rowId — dark', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        home: const RelationshipDetailsPage(relationshipId: _pipId),
        device: proDevice,
        brightness: Brightness.dark,
        overrides: personOverrides(
          report: briefing(),
          state: makeTestState(agentId: agentId),
        ),
      );
      await scrollToRow(tester, rowId);

      expect(
        find.byKey(ValueKey('person-timeline-row-$rowId')),
        findsOneWidget,
      );
      await captureScreenshot(tester, name, subdir: _subdir);
    });
  }

  testWidgets('mobile person page, About and the timeline — dark', (
    tester,
  ) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(
        report: briefing(),
        state: makeTestState(agentId: agentId),
      ),
    );
    final about = find.byKey(const ValueKey('person-about'));
    await tester.scrollUntilVisible(
      about,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(about), alignment: 0.05);
    await tester.pumpAndSettle();
    // On a phone About is its heading until opened.
    await tester.tap(about);
    await tester.pumpAndSettle();

    expect(find.textContaining('thermal scarf'), findsOneWidget);
    await captureScreenshot(
      tester,
      'person_about_mobile_dark',
      subdir: _subdir,
    );
  });

  testWidgets('mobile person page, an empty timeline — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _hanaId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(timeline: const []),
    );
    final empty = find.byKey(const ValueKey('person-timeline-empty'));
    await tester.scrollUntilVisible(
      empty,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await captureScreenshot(
      tester,
      'person_timeline_empty_mobile_dark',
      subdir: _subdir,
    );
  });

  for (final (device, suffix) in [
    (proDevice, 'mobile'),
    (desktopDevice, 'desktop'),
  ]) {
    testWidgets('$suffix person page, the create menu — dark', (tester) async {
      await pumpSurface(
        tester,
        home: const RelationshipDetailsPage(relationshipId: _pipId),
        device: device,
        brightness: Brightness.dark,
        overrides: personOverrides(
          report: briefing(),
          state: makeTestState(agentId: agentId),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('person-action-add')));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('person-create-note')),
        findsOneWidget,
      );
      await captureScreenshot(
        tester,
        'person_create_menu_${suffix}_dark',
        subdir: _subdir,
      );
    });

    // The overflow menu every agent surface shares with the goal page.
    testWidgets('$suffix person page, the overflow menu — dark', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        home: const RelationshipDetailsPage(relationshipId: _pipId),
        device: device,
        brightness: Brightness.dark,
        overrides: personOverrides(
          report: briefing(),
          state: makeTestState(agentId: agentId),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('person-menu-trigger')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('person-menu-edit')), findsOneWidget);
      await captureScreenshot(
        tester,
        'person_overflow_menu_${suffix}_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$suffix person page, a new note — dark', (tester) async {
      await pumpSurface(
        tester,
        home: const RelationshipDetailsPage(relationshipId: _pipId),
        device: device,
        brightness: Brightness.dark,
        overrides: personOverrides(
          report: briefing(),
          state: makeTestState(agentId: agentId),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('person-action-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('person-create-note')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('person-note-text')),
          matching: find.byType(EditableText),
        ),
        'Collects antique sextants — the brass ones.',
      );
      await tester.pumpAndSettle();

      await captureScreenshot(
        tester,
        'person_note_sheet_${suffix}_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$suffix person page, planning a meeting — dark', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        home: const RelationshipDetailsPage(relationshipId: _pipId),
        device: device,
        brightness: Brightness.dark,
        overrides: personOverrides(
          report: briefing(),
          state: makeTestState(agentId: agentId),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('person-action-add')));
      await tester.pumpAndSettle();
      // The sheet's default start is read off the clock: the rig's own day.
      await withClock(Clock.fixed(_now), () async {
        await tester.tap(find.byKey(const ValueKey('person-create-meeting')));
        await tester.pumpAndSettle();
      });

      expect(find.text('Meet Pip'), findsOneWidget);
      expect(find.text('Fri 14 Aug · 15:00'), findsOneWidget);
      await captureScreenshot(
        tester,
        'person_meeting_sheet_${suffix}_dark',
        subdir: _subdir,
      );
    });
  }

  // The rows are the Tasks list's grouped rows: hovered, the fill spans the
  // row.
  testWidgets('desktop person page, a timeline row hovered — dark', (
    tester,
  ) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: desktopDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(
        report: briefing(),
        state: makeTestState(agentId: agentId),
      ),
    );
    await scrollToRow(tester, 'check-pip-3');
    final row = find.byKey(const ValueKey('person-timeline-row-check-pip-3'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(row));
    addTearDown(mouse.removePointer);
    await tester.pumpAndSettle();

    await captureScreenshot(
      tester,
      'person_timeline_hover_desktop_dark',
      subdir: _subdir,
    );
  });

  // Dark is the reference; light and large German text are the edges the
  // task page is held to as well.
  for (final (variant, brightness, scale, locale) in [
    ('dark', Brightness.dark, 1.0, null),
    ('light', Brightness.light, 1.0, null),
    ('large_text_de', Brightness.dark, 1.6, const Locale('de')),
  ]) {
    testWidgets('mobile check-in detail — $variant', (tester) async {
      final held = [pipTake, pipCorrection];
      // The real entry controller, so the comment opens in its editor the way
      // it does in the app.
      for (final entry in held) {
        when(
          () => getIt<JournalDb>().journalEntityById(entry.id),
        ).thenAnswer((_) async => entry);
      }
      await pumpSurface(
        tester,
        // As `CheckInDetailPage` mounts it: on a phone the view leads back.
        home: Scaffold(
          body: SafeArea(
            child: CheckInDetailView(
              relationshipId: _pipId,
              checkInId: 'check-pip-3',
              onBack: () {},
            ),
          ),
        ),
        device: proDevice,
        brightness: brightness,
        textScaler: TextScaler.linear(scale),
        locale: locale,
        overrides: [
          ...personOverrides(report: briefing()),
          sortedLinkedEntriesProvider('check-pip-3').overrideWith(
            (ref) => [
              for (final entry in held)
                EntryLink.basic(
                  id: 'check-pip-3->${entry.id}',
                  fromId: 'check-pip-3',
                  toId: entry.id,
                  createdAt: entry.meta.dateFrom,
                  updatedAt: entry.meta.dateFrom,
                  vectorClock: null,
                ),
            ],
          ),
        ],
      );

      expect(
        find.byKey(const ValueKey('check-in-detail-note')),
        findsOneWidget,
      );
      await captureScreenshot(
        tester,
        'check_in_open_mobile_$variant',
        subdir: _subdir,
      );
    });
  }

  testWidgets('desktop check-in detail — dark', (tester) async {
    final held = [pipTake, pipCorrection];
    // The real entry controller, so the comment opens in its editor the way
    // it does in the app.
    for (final entry in held) {
      when(
        () => getIt<JournalDb>().journalEntityById(entry.id),
      ).thenAnswer((_) async => entry);
    }
    await pumpSurface(
      tester,
      // As the People pane mounts it: on desktop too the view leads back.
      home: Scaffold(
        body: SafeArea(
          child: CheckInDetailView(
            relationshipId: _pipId,
            checkInId: 'check-pip-3',
            onBack: () {},
          ),
        ),
      ),
      device: desktopDevice,
      brightness: Brightness.dark,
      overrides: [
        ...personOverrides(report: briefing()),
        sortedLinkedEntriesProvider('check-pip-3').overrideWith(
          (ref) => [
            for (final entry in held)
              EntryLink.basic(
                id: 'check-pip-3->${entry.id}',
                fromId: 'check-pip-3',
                toId: entry.id,
                createdAt: entry.meta.dateFrom,
                updatedAt: entry.meta.dateFrom,
                vectorClock: null,
              ),
          ],
        ),
      ],
    );

    expect(find.byKey(const ValueKey('check-in-detail-note')), findsOneWidget);
    await captureScreenshot(
      tester,
      'check_in_open_desktop_dark',
      subdir: _subdir,
    );
  });

  // The second place a check-in is dictated: more audio on one already
  // logged, where the recorder takes the action bar's place. Captured so
  // the voice anatomy can be compared with the composer's.
  for (final (device, viewport) in [
    (proDevice, 'mobile'),
    (desktopDevice, 'desktop'),
  ]) {
    testWidgets('$viewport check-in detail, dictating — dark', (tester) async {
      final held = [pipTake, pipCorrection];
      for (final entry in held) {
        when(
          () => getIt<JournalDb>().journalEntityById(entry.id),
        ).thenAnswer((_) async => entry);
      }
      final recorder = FakeAudioRecorderController();
      await pumpSurface(
        tester,
        // As the page and the pane mount it: the view leads back.
        home: Scaffold(
          body: SafeArea(
            child: CheckInDetailView(
              relationshipId: _pipId,
              checkInId: 'check-pip-3',
              onBack: () {},
            ),
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: [
          ...personOverrides(report: briefing(), recorder: () => recorder),
          checkInTranscriptionServiceProvider.overrideWithValue(
            StubCheckInTranscriptionService(),
          ),
          sortedLinkedEntriesProvider('check-pip-3').overrideWith(
            (ref) => [
              for (final entry in held)
                EntryLink.basic(
                  id: 'check-pip-3->${entry.id}',
                  fromId: 'check-pip-3',
                  toId: entry.id,
                  createdAt: entry.meta.dateFrom,
                  updatedAt: entry.meta.dateFrom,
                  vectorClock: null,
                ),
            ],
          ),
        ],
      );

      await tester.tap(find.byKey(const ValueKey('check-in-detail-dictate')));
      // By hand: the recorder's orb breathes while the take is live.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(recorder.recordCalls.single.linkedId, 'check-pip-3');
      // A full window of samples, 20 ms apart as the controller ticks, ending
      // at 0:23: the level line samples on each new tick, so a constant
      // clock would leave it a single bar.
      for (var i = 0; i < RecordingLevelLine.levelWindow; i++) {
        recorder.tick(
          progress:
              const Duration(seconds: 23) -
              const Duration(milliseconds: 20) *
                  (RecordingLevelLine.levelWindow - 1 - i),
          dBFS: -48 + 30 * math.sin(i / 3).abs(),
        );
        await tester.pump();
      }
      expect(
        find.byKey(const ValueKey('check-in-inline-recorder')),
        findsOne,
        reason: "the recorder takes the action bar's place",
      );
      await captureScreenshot(
        tester,
        'check_in_detail_dictating_${viewport}_dark',
        subdir: _subdir,
      );
    });
  }

  testWidgets('mobile person page, post-call offer — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(
        report: briefing(),
        state: makeTestState(agentId: agentId),
        pending: (
          relationshipId: _pipId,
          interactionType: CheckInInteractionType.call,
          startedAt: _now.subtract(const Duration(minutes: 11)),
        ),
      ),
    );

    final offer = find.byType(PostInteractionPrompt);
    await tester.scrollUntilVisible(
      offer,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('about 11 min'),
      findsOneWidget,
      reason: 'the offer names the evidence it was built from',
    );
    expect(
      find.textContaining('Did you reach'),
      findsOneWidget,
      reason: 'it asks about the call rather than asserting one happened',
    );
    await captureScreenshot(
      tester,
      'person_page_post_call_mobile_dark',
      subdir: _subdir,
    );
  });

  // -----------------------------------------------------------------
  // The banner's other two states: on its way, and folded.
  // -----------------------------------------------------------------
  testWidgets('mobile person page, banner arriving — dark', (tester) async {
    when(() => repository.getRelationshipById(_pipId)).thenAnswer(
      (_) async => pip.copyWith(
        data: pip.data.copyWith(bannerImageId: _skuaArriving.id),
      ),
    );

    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(report: briefing()),
    );

    expect(
      find.byKey(const ValueKey('person-hero-scrim')),
      findsOneWidget,
      reason: 'the stand-in wears the same scrim the picture will',
    );
    expectPhotosDrawn(tester);
    await captureScreenshot(
      tester,
      'person_page_banner_arriving_mobile_dark',
      subdir: _subdir,
    );
  });

  testWidgets('mobile person page, hero folded onto the banner — dark', (
    tester,
  ) async {
    await pumpSurface(
      tester,
      home: const RelationshipDetailsPage(relationshipId: _pipId),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(report: briefing()),
    );
    await withClock(Clock.fixed(_now), () async {
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -320),
      );
      await tester.pumpAndSettle();
    });

    expect(
      find.byKey(const ValueKey('person-hero-title')),
      findsOneWidget,
      reason: 'the name has swapped into the bar, over the picture',
    );
    expectPhotosDrawn(tester);
    await captureScreenshot(
      tester,
      'person_page_banner_folded_mobile_dark',
      subdir: _subdir,
    );
  });

  // -----------------------------------------------------------------
  // The six faces of the relationship agent card, captured on the card
  // itself: five of them never appear on a page in any other fixture.
  // -----------------------------------------------------------------
  // Built lazily: the overrides close over mocks that only exist per test.
  final agentFaces = <String, List<Override> Function()>{
    'not_enrolled': personOverrides,
    'no_briefing': () =>
        personOverrides(state: makeTestState(agentId: agentId)),
    'running': () => personOverrides(
      state: makeTestState(agentId: agentId),
      running: true,
    ),
    // An update running over an earlier briefing: the briefing stays put
    // under the spinner until the new one lands.
    'running_with_briefing': () => personOverrides(
      report: briefing(createdAt: _now.subtract(const Duration(days: 6))),
      state: makeTestState(agentId: agentId),
      running: true,
    ),
    'failed': () => personOverrides(
      state: makeTestState(
        agentId: agentId,
        consecutiveFailureCount: 2,
        lastWakeAt: _now.subtract(const Duration(minutes: 20)),
      ),
    ),
    'current': () => personOverrides(
      report: briefing(),
      state: makeTestState(agentId: agentId),
      totalTokens: 18432,
    ),
    'out_of_date': () => personOverrides(
      report: briefing(createdAt: _now.subtract(const Duration(days: 6))),
      state: makeTestState(
        agentId: agentId,
      ).copyWith(reportStaleAt: _now.subtract(const Duration(hours: 2))),
      totalTokens: 24096,
    ),
  };

  for (final face in agentFaces.entries) {
    testWidgets('mobile agent card, ${face.key} — dark', (tester) async {
      final enrolled = face.key != 'not_enrolled';
      await pumpSurface(
        tester,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: RelationshipBriefingCard(
              relationship: enrolled ? pip : mo,
              checkIns: enrolled ? pipCheckIns : const [],
            ),
          ),
        ),
        device: proDevice,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(face.value()),
        settle: !face.key.startsWith('running'),
      );

      expect(
        find.byType(RelationshipBriefingCard),
        findsOneWidget,
        reason: 'the ${face.key} face renders as a card, not an error',
      );
      await captureScreenshot(
        tester,
        'agent_card_${face.key}_mobile_dark',
        subdir: _subdir,
      );
    });
  }

  testWidgets('mobile agent card with task proposals — dark', (tester) async {
    const item = ChangeItem(
      toolName: 'create_and_link_task',
      args: {'title': 'Send Pip the krill contract draft'},
      humanSummary: 'Create task: Send Pip the krill contract draft',
    );
    const second = ChangeItem(
      toolName: 'create_and_link_task',
      args: {'title': 'Book the pad-3 walkthrough'},
      humanSummary: 'Create task: Book the pad-3 walkthrough',
    );
    final set = makeTestChangeSet(
      id: 'set-pip',
      runKey: 'run-pip',
      agentId: agentId,
      taskId: _pipId,
      items: [item, second],
    );

    await pumpSurface(
      tester,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: RelationshipBriefingCard(
            relationship: pip,
            checkIns: pipCheckIns,
          ),
        ),
      ),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: personOverrides(
        report: briefing(),
        state: makeTestState(agentId: agentId),
        proposals: RelationshipProposalSnapshot(
          suggestions: UnifiedSuggestionList(
            open: [
              PendingSuggestion(
                changeSet: set,
                itemIndex: 0,
                item: item,
                fingerprint: ChangeItem.fingerprint(item),
              ),
              PendingSuggestion(
                changeSet: set,
                itemIndex: 1,
                item: second,
                fingerprint: ChangeItem.fingerprint(second),
              ),
            ],
            activity: const [],
          ),
        ),
      ),
    );

    expect(
      find.byType(ProposalRow),
      findsNWidgets(2),
      reason: 'the band lists the commitments the agent read out of check-ins',
    );
    await captureScreenshot(
      tester,
      'agent_card_proposals_mobile_dark',
      subdir: _subdir,
    );
  });

  // -----------------------------------------------------------------
  // Modals: the check-in sheet and the person form, on both viewports —
  // the modal system takes its bottom-sheet branch on a phone and its
  // centred-dialog branch on a desktop, so both are worth having.
  // -----------------------------------------------------------------
  for (final (device, viewport) in [
    (proDevice, 'mobile'),
    (desktopDevice, 'desktop'),
  ]) {
    testWidgets('$viewport check-in capture sheet — dark', (tester) async {
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => showCheckInCaptureSheet(
            context: context,
            relationshipId: _pipId,
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );
      await openModal(tester);

      // One composer, opening on the narrative with Dictate inside it —
      // no choice sheet first.
      expect(find.byKey(const ValueKey('check-in-narrative')), findsOne);
      expect(find.byKey(const ValueKey('check-in-dictate')), findsOne);
      expect(find.text('with Pip · last spoke Sat 1 Aug'), findsOne);
      expect(
        find.byKey(const ValueKey('check-in-save')),
        findsOneWidget,
        reason: 'Save is pinned, not below the fold',
      );
      expect(
        find.text('Add a few words to save'),
        findsOneWidget,
        reason: 'a held Save says why',
      );
      expect(
        find.byKey(const ValueKey('check-in-more')),
        findsOneWidget,
        reason: 'topics and the next-time fields start folded',
      );
      await captureScreenshot(
        tester,
        'check_in_capture_${viewport}_dark',
        subdir: _subdir,
      );
      await tester.tap(find.byKey(const ValueKey('check-in-started')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await captureScreenshot(
        tester,
        'check_in_time_${viewport}_dark',
        subdir: _subdir,
      );
    });

    // Speak your mind (plan 2026-10-15): the recorder under what a capture
    // can be and over where it will be sorted, then the review of what the
    // words sorted into.
    testWidgets('$viewport speak about a person — dark', (tester) async {
      final recorder = FakeAudioRecorderController();
      final transcription = StubCheckInTranscriptionService(
        transcript:
            'Just got off the phone with Pip, about twenty minutes. The launch '
            'countdown is on track, but the krill contract still worries '
            'them. Coffee at the ice garden on Sunday at three. I need to '
            'send them the contract draft by Thursday.',
      );
      final sorter = PersonCaptureSorter(
        modelFor: (_) async => (
          modelId: 'glm-5.2',
          provider: AiConfigInferenceProvider(
            id: 'melious',
            baseUrl: 'https://example.invalid',
            apiKey: '',
            name: 'Melious',
            createdAt: _now,
            inferenceProviderType: InferenceProviderType.melious,
          ),
          route: const InferenceRouteSnapshot(
            providerModelId: 'glm-5.2',
            modelName: 'GLM 5.2',
            servingProviderType: InferenceProviderType.melious,
            servingProviderName: 'Melious',
            runtimeSettings: {},
          ),
          supportsTools: true,
        ),
        generate:
            ({
              required prompt,
              required systemMessage,
              required model,
              required categoryId,
            }) async => [
              ChatCompletionMessageToolCall(
                id: 'call-1',
                type: ChatCompletionMessageToolCallType.function,
                function: ChatCompletionMessageFunctionCall(
                  name: personCaptureSortToolName,
                  arguments: jsonEncode({
                    'oneLiner': 'Pip called about the launch countdown.',
                    'items': [
                      {
                        'kind': 'checkIn',
                        'interactionType': 'call',
                        'startedAt': '2026-08-13T13:45',
                        'durationMinutes': 20,
                        'summary':
                            'The launch countdown is on track; the krill '
                            'contract still worries them.',
                        'bringUp': 'The krill contract.',
                      },
                      {
                        'kind': 'meeting',
                        'title': 'Coffee at the ice garden',
                        'start': '2026-08-16T15:00',
                      },
                      {
                        'kind': 'task',
                        'title': 'Send Pip the krill contract draft',
                        'dueDate': '2026-08-20',
                      },
                    ],
                  }),
                ),
              ),
            ],
      );
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) =>
              showPersonCaptureSheet(context: context, person: pip),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: [
          ...personOverrides(recorder: () => recorder),
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
          personCaptureSorterProvider.overrideWithValue(sorter),
        ],
      );
      await withClock(Clock.fixed(_now), () async {
        await tester.tap(find.byKey(const ValueKey('open-modal')));
        // By hand: the recorder's orb breathes while the take is live.
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        for (var i = 0; i < RecordingLevelLine.levelWindow; i++) {
          recorder.tick(
            progress:
                const Duration(seconds: 41) -
                const Duration(milliseconds: 20) *
                    (RecordingLevelLine.levelWindow - 1 - i),
            dBFS: -48 + 30 * math.sin(i / 3).abs(),
          );
          await tester.pump();
        }
        await captureScreenshot(
          tester,
          'person_capture_recording_${viewport}_dark',
          subdir: _subdir,
        );

        await tester.tap(find.byKey(const ValueKey('stop_recording')));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.byKey(const ValueKey('person-capture-item-2')), findsOne);
        await captureScreenshot(
          tester,
          'person_capture_review_${viewport}_dark',
          subdir: _subdir,
        );
      });
    });

    // The recorder in place of the text (design 2026-09-13, options 1b /
    // 2b), then the take it leaves under the note (ADR 0062): its words on
    // their way with Save already free, and the words landed on the take.
    testWidgets('$viewport check-in dictation phases — dark', (tester) async {
      final recorder = FakeAudioRecorderController();
      final gate = Completer<String?>();
      final transcription = StubCheckInTranscriptionService(gate: gate);
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => showCheckInCaptureSheet(
            context: context,
            relationshipId: _pipId,
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: [
          ...personOverrides(recorder: () => recorder),
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
        ],
      );
      await openModal(tester);
      // Under the fixed clock throughout, so the start chip keeps reading
      // `Now · 14:05` in every phase.
      await withClock(Clock.fixed(_now), () async {
        await tester.enterText(
          find.byKey(const ValueKey('check-in-narrative')),
          'Krill contract before the freeze.',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('check-in-dictate')));
        // By hand: the recorder's orb breathes for as long as the take is
        // live, so the tree never settles until Stop.
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(
          find.byKey(const ValueKey('check-in-inline-recorder')),
          findsOne,
          reason: 'the recorder replaces the text, not the sheet',
        );
        // A live level strip and a running clock, the way a real take looks.
        // A full window of samples, 20 ms apart as the controller ticks, ending
        // at 0:23: the level line samples on each new tick, so a constant
        // clock would leave it a single bar.
        for (var i = 0; i < RecordingLevelLine.levelWindow; i++) {
          recorder.tick(
            progress:
                const Duration(seconds: 23) -
                const Duration(milliseconds: 20) *
                    (RecordingLevelLine.levelWindow - 1 - i),
            dBFS: -48 + 30 * math.sin(i / 3).abs(),
          );
          await tester.pump();
        }
        expect(find.textContaining('Recording ·'), findsOne);
        await captureScreenshot(
          tester,
          'check_in_recording_${viewport}_dark',
          subdir: _subdir,
        );

        await tester.tap(find.byKey(const ValueKey('stop_recording')));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.text('You can save now — the words follow.'), findsOne);
        expect(
          tester
              .widget<DesignSystemButton>(
                find.byKey(const ValueKey('check-in-save')),
              )
              .onPressed,
          isNotNull,
          reason: 'Save does not wait for the words',
        );
        await captureScreenshot(
          tester,
          'check_in_transcribing_${viewport}_dark',
          subdir: _subdir,
        );

        gate.complete(
          'Reviewed the penguin habitat launch with Pip. The window slips a '
          'week; Pip is calm about it but wants the krill contract signed '
          'before the freeze.',
        );
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is RecordingTranscript && w.status == TranscriptStatus.heard,
          ),
          findsOne,
        );
        // The note stays the user's: the words are the take's, and beside
        // a take the note's count would read as the take's, so it goes.
        // The desktop dialog shows the shortcut it is the one place to use
        // — macOS's, as the theme's platform now says.
        expect(find.textContaining('5 words'), findsNothing);
        if (viewport == 'desktop') {
          expect(find.textContaining('⌘Enter to save'), findsOne);
        }
        await captureScreenshot(
          tester,
          'check_in_transcript_ready_${viewport}_dark',
          subdir: _subdir,
        );

        // Removed: the offer to put it back stands in the take's slot.
        await tester.tap(find.byKey(const ValueKey('check-in-take-remove')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('check-in-take-undo')), findsOne);
        await captureScreenshot(
          tester,
          'check_in_take_removed_${viewport}_dark',
          subdir: _subdir,
        );
      });
    });

    // Words that say when, how long and how: the chips they name fill in,
    // and the caption under them says where the values came from.
    testWidgets('$viewport check-in dictation fills the chips — dark', (
      tester,
    ) async {
      final recorder = FakeAudioRecorderController();
      final transcription = StubCheckInTranscriptionService(
        transcript:
            'Video call with Pip at 1 pm, we talked for about 45 minutes '
            'about the krill contract before the freeze.',
      );
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => showCheckInCaptureSheet(
            context: context,
            relationshipId: _pipId,
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: [
          ...personOverrides(recorder: () => recorder),
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
        ],
      );
      await openModal(tester);
      await withClock(Clock.fixed(_now), () async {
        await tester.tap(find.byKey(const ValueKey('check-in-dictate')));
        // By hand: the orb breathes while the take is live.
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.tap(find.byKey(const ValueKey('stop_recording')));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        await tester.pumpAndSettle();
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is RecordingTranscript && w.status == TranscriptStatus.heard,
          ),
          findsOne,
        );
        expect(
          find.byKey(const ValueKey('check-in-dictation-strip')),
          findsOne,
          reason: 'the chips the words name are filled, and say so',
        );
        await captureScreenshot(
          tester,
          'check_in_dictation_fills_chips_${viewport}_dark',
          subdir: _subdir,
        );
      });
    });

    testWidgets('$viewport check-in dictation failures — dark', (tester) async {
      final recorder = FakeAudioRecorderController(
        recordFailure: AudioRecordingFailure.permissionDenied,
      );
      final transcription = StubCheckInTranscriptionService();
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => showCheckInCaptureSheet(
            context: context,
            relationshipId: _pipId,
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: [
          ...personOverrides(recorder: () => recorder),
          checkInTranscriptionServiceProvider.overrideWithValue(transcription),
        ],
      );
      await openModal(tester);
      await withClock(Clock.fixed(_now), () async {
        await tester.tap(find.byKey(const ValueKey('check-in-dictate')));
        await tester.pumpAndSettle();
        expect(find.text('Allow microphone access'), findsOne);
        // The callout owns the failure; the header stays at rest.
        expect(find.text('Microphone unavailable'), findsNothing);
        await captureScreenshot(
          tester,
          'check_in_mic_denied_${viewport}_dark',
          subdir: _subdir,
        );

        // The microphone allowed after all — the field's Dictate records
        // again — and then the transcript never comes: the take keeps its
        // retry, and Save does not wait for it.
        recorder.recordFailure = null;
        await tester.tap(find.byKey(const ValueKey('check-in-dictate')));
        for (var i = 0; i < 4; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        recorder.tick(progress: const Duration(seconds: 23));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('stop_recording')));
        await tester.pumpAndSettle();
        expect(find.text('Not transcribed'), findsOneWidget);
        expect(find.widgetWithText(DesignSystemButton, 'Retry'), findsOne);
        expect(
          tester
              .widget<DesignSystemButton>(
                find.byKey(const ValueKey('check-in-save')),
              )
              .onPressed,
          isNotNull,
        );
        await captureScreenshot(
          tester,
          'check_in_transcript_missing_${viewport}_dark',
          subdir: _subdir,
        );
      });
    });

    // Accessibility pair for the composer: the light theme, and the
    // handover's option 1h — the largest text scale, in German, so the
    // chips wrap, the actions stack and nothing truncates.
    if (device.isPhone) {
      testWidgets('mobile check-in capture sheet — light', (tester) async {
        await pumpSurface(
          tester,
          home: _ModalHost(
            open: (context) => showCheckInCaptureSheet(
              context: context,
              relationshipId: _pipId,
            ),
          ),
          device: device,
          brightness: Brightness.light,
          overrides: withServiceOverrides(personOverrides()),
        );
        await openModal(tester);
        expect(find.byKey(const ValueKey('check-in-dictate')), findsOne);
        await captureScreenshot(
          tester,
          'check_in_capture_mobile_light',
          subdir: _subdir,
        );
      });

      testWidgets('mobile check-in capture sheet — large text, German', (
        tester,
      ) async {
        await pumpSurface(
          tester,
          home: _ModalHost(
            open: (context) => showCheckInCaptureSheet(
              context: context,
              relationshipId: _pipId,
            ),
          ),
          device: device,
          brightness: Brightness.dark,
          overrides: withServiceOverrides(personOverrides()),
          textScaler: const TextScaler.linear(1.6),
          locale: const Locale('de'),
        );
        await openModal(tester);
        expect(find.text('Check-in erfassen'), findsOne);
        expect(find.byKey(const ValueKey('check-in-dictate')), findsOne);
        await captureScreenshot(
          tester,
          'check_in_capture_mobile_large_text_de',
          subdir: _subdir,
        );
      });

      testWidgets('mobile agent card, current — large text', (tester) async {
        await pumpSurface(
          tester,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: RelationshipBriefingCard(
                relationship: pip,
                checkIns: pipCheckIns,
              ),
            ),
          ),
          device: device,
          brightness: Brightness.dark,
          overrides: personOverrides(
            report: briefing(),
            state: makeTestState(agentId: agentId),
            totalTokens: 18432,
          ),
          textScaler: const TextScaler.linear(1.6),
        );
        await captureScreenshot(
          tester,
          'agent_card_current_mobile_large_text',
          subdir: _subdir,
        );
      });
    }

    testWidgets('$viewport check-in edit sheet — dark', (tester) async {
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => showCheckInEditSheet(
            context: context,
            checkIn: pipCheckIns.first,
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );
      await openModal(tester);

      expect(
        find.byKey(const ValueKey('check-in-delete')),
        findsOneWidget,
        reason: 'editing adds delete to the pinned bar',
      );
      expect(
        find.text('The krill contract deadline on the 28th.'),
        findsOneWidget,
        reason: 'More is unfolded when the check-in carries next-time fields',
      );
      await captureScreenshot(
        tester,
        'check_in_edit_${viewport}_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$viewport person form, add — dark', (tester) async {
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => _pushEditor(context, null),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );
      await openModal(tester);

      expect(
        find.byKey(const ValueKey('person-form-who-section')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('person-form-reach-section')),
        findsOneWidget,
        reason: 'the form is its sections: Who, How to reach them, Your agent',
      );
      await captureScreenshot(
        tester,
        'person_form_add_${viewport}_dark',
        subdir: _subdir,
      );

      // The same form with reminders switched on: the interval choice only
      // exists in this state, so a capture with the switch off cannot show
      // whether it is honest.
      await tester.ensureVisible(find.byType(DesignSystemToggle));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DesignSystemToggle));
      await tester.pumpAndSettle();
      expect(_selectedPillLabels(tester), ['Monthly']);
      await tester.ensureVisible(find.text('Quarterly'));
      await tester.pumpAndSettle();
      await captureScreenshot(
        tester,
        'person_form_add_reminders_on_${viewport}_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$viewport person form, edit — dark', (tester) async {
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => _pushEditor(context, _pipId),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );
      // The Photo card's banner strip decodes at the card's width.
      await warmAfterDryRun(
        tester,
        open: () => openModal(tester),
        close: () async =>
            tester.state<NavigatorState>(find.byType(Navigator).last).pop(),
        measure: find.byKey(const ValueKey('person-form-banner-preview')),
        keyFor: (strip) => boundedFileImage(
          getFullImagePath(_pipBanner),
          bounds: strip,
          devicePixelRatio: _mediaQueryFor(device).devicePixelRatio,
        ),
      );
      await openModal(tester);

      expect(
        find.text('Commander Pip Frostbeak'),
        findsOneWidget,
        reason: 'the edit form is prefilled from the person',
      );
      expect(
        find.byKey(const ValueKey('person-form-photo-card')),
        findsOneWidget,
        reason: 'editing an existing person offers the Photo card',
      );
      expect(
        find.byKey(const ValueKey('person-form-save')),
        findsOneWidget,
      );
      expectPhotosDrawn(tester);
      await captureScreenshot(
        tester,
        'person_form_edit_${viewport}_dark',
        subdir: _subdir,
      );
      // The form's close: the agent's section, as the goal editor ends.
      final agent = find.byKey(const ValueKey('person-form-agent-section'));
      await tester.ensureVisible(agent);
      await tester.pumpAndSettle();
      await captureScreenshot(
        tester,
        'person_form_edit_${viewport}_agent_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$viewport person form, edit, image on clipboard — dark', (
      tester,
    ) async {
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => _pushEditor(context, _pipId),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: [
          ...personOverrides(),
          clipboardHasImageProvider.overrideWith((ref) async => true),
        ],
      );
      // The Photo card's banner strip decodes at the card's width.
      await warmAfterDryRun(
        tester,
        open: () => openModal(tester),
        close: () async =>
            tester.state<NavigatorState>(find.byType(Navigator).last).pop(),
        measure: find.byKey(const ValueKey('person-form-banner-preview')),
        keyFor: (strip) => boundedFileImage(
          getFullImagePath(_pipBanner),
          bounds: strip,
          devicePixelRatio: _mediaQueryFor(device).devicePixelRatio,
        ),
      );
      await openModal(tester);

      expect(
        find.text('Commander Pip Frostbeak'),
        findsOneWidget,
        reason: 'the edit form is prefilled from the person',
      );
      expect(
        find.byKey(const ValueKey('person-form-photo-card')),
        findsOneWidget,
        reason: 'editing an existing person offers the Photo card',
      );
      expect(
        find.byKey(const ValueKey('person-form-save')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('person-form-banner-paste')),
        findsOneWidget,
        reason: 'an image on the clipboard offers Paste for the banner',
      );
      expectPhotosDrawn(tester);
      await captureScreenshot(
        tester,
        'person_form_edit_clipboard_image_${viewport}_dark',
        subdir: _subdir,
      );
    });

    // ---------------------------------------------------------------
    // The agent conversation: a page on a phone, the detail pane on a
    // desktop.
    // ---------------------------------------------------------------
    // Before the first message: who the empty state and the input address.
    testWidgets('$viewport person chat, empty — dark', (tester) async {
      await pumpSurface(
        tester,
        home: device.isPhone
            ? const Scaffold(
                body: RelationshipChatPane(relationshipId: _pipId),
              )
            : const RelationshipsPage(),
        device: device,
        brightness: Brightness.dark,
        selectedId: _pipId,
        desktopChat: true,
        overrides: [
          ...personOverrides(report: briefing()),
          agentChatProjectionProvider(
            agentId,
          ).overrideWith((ref) async => const []),
        ],
      );

      expect(
        find.text('Commander Pip Frostbeak · briefing agent'),
        findsOneWidget,
      );
      await captureScreenshot(
        tester,
        'person_chat_empty_${viewport}_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$viewport person chat — dark', (tester) async {
      await pumpSurface(
        tester,
        home: device.isPhone
            ? const Scaffold(
                body: RelationshipChatPane(relationshipId: _pipId),
              )
            : const RelationshipsPage(),
        device: device,
        brightness: Brightness.dark,
        selectedId: _pipId,
        desktopChat: true,
        overrides: [
          ...personOverrides(report: briefing()),
          agentChatProjectionProvider(agentId).overrideWith(
            (ref) async => [
              AgentChatMessage(
                id: 'm1',
                role: AgentChatRole.user,
                text: 'What should I bring up with Pip this week?',
                createdAt: _now.subtract(const Duration(minutes: 6)),
              ),
              AgentChatMessage(
                id: 'm2',
                role: AgentChatRole.agent,
                text:
                    'The krill contract. Pip asked you to carry it on the '
                    'call of 1 August and the deadline is the 28th.',
                createdAt: _now.subtract(const Duration(minutes: 5)),
                runKey: 'run-pip',
              ),
            ],
          ),
        ],
      );

      expect(
        find.text('Commander Pip Frostbeak · briefing agent'),
        findsOneWidget,
        reason: 'the identity header says who is answering',
      );
      expect(
        find.text('Knows your check-ins, not the channels'),
        findsOneWidget,
        reason: 'and what they can see, before the user asks',
      );
      await captureScreenshot(
        tester,
        'person_chat_${viewport}_dark',
        subdir: _subdir,
      );
    });
  }

  // -----------------------------------------------------------------
  // The avatar's own surfaces: the sheet under it, and the crop.
  // -----------------------------------------------------------------
  for (final (device, viewport) in [
    (proDevice, 'mobile'),
    (desktopDevice, 'desktop'),
  ]) {
    testWidgets('$viewport person photo sheet — dark', (tester) async {
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) =>
              showPersonAvatarSheet(context: context, relationship: pip),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );
      await openModal(tester);

      expect(find.text('Photo of Commander Pip Frostbeak'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('person-photo-remove')),
        findsOneWidget,
        reason: 'Pip has a photo, so the sheet offers all three rows',
      );
      await captureScreenshot(
        tester,
        'person_photo_sheet_${viewport}_dark',
        subdir: _subdir,
      );
    });

    testWidgets('$viewport avatar crop — dark', (tester) async {
      Future<void> open() => openModal(tester);
      await pumpSurface(
        tester,
        home: _ModalHost(
          open: (context) => showAvatarCropSheet(
            context: context,
            relationship: pip,
            imageId: _pipPhoto.id,
            initial: pip.data.avatarCrop,
          ),
        ),
        device: device,
        brightness: Brightness.dark,
        overrides: withServiceOverrides(personOverrides()),
      );

      await warmAfterDryRun(
        tester,
        open: open,
        close: () =>
            tester.tap(find.byKey(const ValueKey('avatar-crop-cancel'))),
        measure: find.byKey(const ValueKey('avatar-crop-viewport')),
        // The crop surface bounds at the deepest zoom from the start, so a
        // pinch never re-decodes.
        keyFor: (viewport) => cappedFileImage(
          getFullImagePath(_pipPhoto),
          size: AvatarCropPicture.decodeBound(
            viewport.width,
            maxAvatarCropScale,
          ),
          devicePixelRatio: _mediaQueryFor(device).devicePixelRatio,
        ),
      );
      await open();

      expect(find.text('Choose the face'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('avatar-crop-preview')),
        findsOneWidget,
        reason: 'the live preview at list size is the commitment moment',
      );
      expectPhotosDrawn(tester);
      await captureScreenshot(
        tester,
        'avatar_crop_${viewport}_dark',
        subdir: _subdir,
      );
    });
  }

  // -----------------------------------------------------------------
  // Contact import, phone only: the address book exists on Android and
  // iOS, and desktop keeps manual channel entry instead.
  // -----------------------------------------------------------------
  final addressBook = <ImportedContact>[
    (
      id: 'c1',
      displayName: 'Commander Pip Frostbeak',
      channels: const [_pipMobile, _pipEmail],
    ),
    (
      id: 'c2',
      displayName: 'Dr. Skua Brightwing',
      channels: const [
        ContactChannel(
          type: ContactChannelType.mobile,
          value: '+15550100456',
        ),
      ],
    ),
    (
      id: 'c3',
      displayName: 'Tilly Snowdrift',
      channels: const [
        ContactChannel(
          type: ContactChannelType.email,
          value: 'tilly@snowdrift.example',
        ),
      ],
    ),
    (id: 'c4', displayName: 'Mo Krillson', channels: const []),
  ];

  testWidgets('mobile contact import, select step — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const ContactImportPage(),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: withServiceOverrides(personOverrides(contacts: addressBook)),
    );

    expect(
      find.byType(CheckboxListTile),
      findsNWidgets(addressBook.length),
      reason: 'picking is the bulk half of the two-step import',
    );
    await captureScreenshot(
      tester,
      'contact_import_select_mobile_dark',
      subdir: _subdir,
    );
  });

  testWidgets('mobile contact import, review step — dark', (tester) async {
    await pumpSurface(
      tester,
      home: const ContactImportPage(),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: [
        ...personOverrides(contacts: addressBook),
        // The review colours each person by the id they will be created
        // under. Pinning those ids to the penguins' own draws the review in
        // exactly the accents the People list and the hero already show —
        // which is the point of the fix, and what keeps the capture stable
        // (a fresh v1 uuid would land on a different accent every run).
        contactImportControllerProvider.overrideWith(
          () => ContactImportController(
            mintPersonId: (contact) => switch (contact.id) {
              'c1' => _pipId,
              'c2' => _skuaId,
              'c3' => _tillyId,
              _ => _moId,
            },
          ),
        ),
      ],
    );

    await tester.tap(find.text('Commander Pip Frostbeak'));
    await tester.tap(find.text('Dr. Skua Brightwing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review 2'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('contact-import-review-c1')),
      findsOneWidget,
      reason: 'the review step is where importance and cadence are decided',
    );
    expect(
      tester
          .widgetList<PersonaAvatar>(find.byType(PersonaAvatar))
          .map((avatar) => avatar.id),
      [_pipId, _skuaId],
      reason: 'the review is coloured by the ids these people will keep',
    );
    expect(
      find.textContaining('contact details stay on this device'),
      findsOneWidget,
      reason: 'the boundary is named before anything is written',
    );
    await captureScreenshot(
      tester,
      'contact_import_review_mobile_dark',
      subdir: _subdir,
    );

    // …and with reminders switched on for the first of them, which is the
    // only state the interval choice appears in.
    await tester.tap(find.byType(DesignSystemToggle).first);
    await tester.pumpAndSettle();
    expect(_selectedPillLabels(tester), ['Monthly']);
    await captureScreenshot(
      tester,
      'contact_import_review_reminders_on_mobile_dark',
      subdir: _subdir,
    );
  });

  // -----------------------------------------------------------------
  // The identity primitives themselves — the whole accent palette and
  // the avatar at every size the feature draws it. This is the surface
  // a photo would replace, so it is captured on its own rather than
  // only as a detail of a page.
  // -----------------------------------------------------------------
  for (final (brightness, theme) in [
    (Brightness.dark, 'dark'),
    (Brightness.light, 'light'),
  ]) {
    testWidgets('persona avatar palette — $theme', (tester) async {
      // Ids chosen so the FNV-1a hash lands one on each palette slot: the
      // sheet shows the whole accent range, not six draws of the same hue.
      final ids = <String>[];
      final seen = <int>{};
      for (var i = 0; seen.length < 6 && i < 500; i++) {
        final id = 'palette-$i';
        final accent = personaAccentForId(id, brightness);
        if (seen.add(accent.toARGB32())) ids.add(id);
      }

      await pumpSurface(
        tester,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    for (final id in ids)
                      PersonaAvatar(initial: id.split('-').last, id: id),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // The three sizes the feature actually draws: 40 on a
                    // People row (the default), 48 (step9) in the import
                    // review, 80 (step11) on the person page hero.
                    for (final size in _avatarSizes) ...[
                      PersonaAvatar(initial: 'P', id: _pipId, size: size),
                      const SizedBox(width: 16),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        device: proDevice,
        brightness: brightness,
        overrides: withServiceOverrides(personOverrides()),
      );

      expect(
        ids,
        hasLength(6),
        reason: 'the palette has six accents and the sheet shows all six',
      );
      expect(find.byType(PersonaAvatar), findsNWidgets(9));
      await captureScreenshot(
        tester,
        'persona_avatar_palette_mobile_$theme',
        subdir: _subdir,
      );
    });
  }

  for (final (brightness, theme) in [
    (Brightness.dark, 'dark'),
    (Brightness.light, 'light'),
  ]) {
    testWidgets('persona avatar, the four faces — $theme', (tester) async {
      // One row per face, the three sizes across: no photo, photo, arriving
      // (stand-in under the ring), id known with nothing to show yet.
      final faces = <(String, String?)>[
        ('No photo', null),
        ('Photo', _pipPhoto.id),
        ('Arriving', _skuaArriving.id),
        ('Id known', _tillyPending.id),
      ];
      await pumpSurface(
        tester,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (label, imageId) in faces) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final size in _avatarSizes) ...[
                        PersonaAvatar(
                          initial: 'P',
                          id: _pipId,
                          size: size,
                          imageId: imageId,
                        ),
                        const SizedBox(width: 16),
                      ],
                      Text(label),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
        device: proDevice,
        brightness: brightness,
        overrides: withServiceOverrides(personOverrides()),
      );

      expect(find.byType(PersonaAvatar), findsNWidgets(12));
      expect(
        find.byKey(const ValueKey('persona-avatar-ring')),
        findsNWidgets(9),
        reason: 'every face but "no photo" wears the ring, at all three sizes',
      );
      expectPhotosDrawn(tester);
      await captureScreenshot(
        tester,
        'persona_avatar_faces_mobile_$theme',
        subdir: _subdir,
      );
    });
  }

  testWidgets('people list rows, every pill kind — dark', (tester) async {
    await pumpSurface(
      tester,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final item in listItems)
                PeopleListRow(
                  item: item,
                  onTap: () {},
                ),
            ],
          ),
        ),
      ),
      device: proDevice,
      brightness: Brightness.dark,
      overrides: withServiceOverrides(personOverrides()),
    );

    expect(find.byType(PeopleListRow), findsNWidgets(listItems.length));
    expect(
      find.text('5 days overdue'),
      findsOneWidget,
      reason: 'an overdue person never reads as "Due <weekday>"',
    );
    await captureScreenshot(
      tester,
      'people_list_rows_mobile_dark',
      subdir: _subdir,
    );
  });
}

/// The People list as a phone shows it: the page with the mobile navigation
/// launcher docked over its bottom edge, carrying the list's create action
/// exactly as the app shell hands it over.
class _PeopleUnderLauncher extends StatelessWidget {
  const _PeopleUnderLauncher();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const RelationshipsPage(),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: MobileNavigationLauncher(
            onOpenMenu: () {},
            pageAction: peopleTabDockAction(context),
          ),
        ),
      ],
    );
  }
}
