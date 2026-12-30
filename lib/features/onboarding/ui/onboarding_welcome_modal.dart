import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/classes/entity_definitions.dart';
import 'package:lotti/classes/onboarding_event.dart';
import 'package:lotti/features/account/state/account_controller.dart';
import 'package:lotti/features/account/state/account_providers.dart';
import 'package:lotti/features/agents/service/agent_template_service.dart';
import 'package:lotti/features/ai/repository/ai_config_repository.dart';
import 'package:lotti/features/ai/state/ai_runtime_settings_controller.dart';
import 'package:lotti/features/ai/util/profile_seeding_service.dart';
import 'package:lotti/features/categories/repository/categories_repository.dart';
import 'package:lotti/features/demo/state/demo_mode_gateway.dart';
import 'package:lotti/features/demo/ui/demo_entry_launcher.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/services/onboarding_first_task_service.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_account_panel.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_api_key_panel.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_category_view.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_companion.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_connect_panel.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_first_words.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_hero.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_stage.dart';
import 'package:lotti/features/onboarding/ui/widgets/onboarding_task_guide.dart';
import 'package:lotti/features/tasks/ui/widgets/task_page_guide.dart';
import 'package:lotti/get_it.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/logic/repositories/onboarding_metrics_repository.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:lotti/utils/goal_routes.dart';
import 'package:lotti/widgets/modal/modal_escape_scope.dart';
import 'package:material_ui/material_ui.dart';

/// The seeded inference profile attached to categories created for a freshly
/// connected provider — so each chosen category resolves to a real model.
String? onboardingSeededProfileId(InferenceProviderType type) => switch (type) {
  InferenceProviderType.melious => profileMeliousId,
  InferenceProviderType.gemini => profileGeminiFlashId,
  InferenceProviderType.lotti => profileLottiId,
  InferenceProviderType.mistral => profileMistralEuId,
  InferenceProviderType.alibaba => profileAlibabaId,
  InferenceProviderType.openAi => profileOpenAiId,
  InferenceProviderType.ollama => profileLocalId,
  _ => null,
};

/// The FTUE front door: a full-screen cinematic route that crossfades through
/// four steps, each asking for one thing — the welcome, the one key to start
/// with (the recommended provider, the others behind a disclosure), the key
/// itself (which creates the provider and runs the existing per-provider FTUE
/// setup natively) and the areas it should work in. In a build with accounts
/// the welcome also leads to signing in with an email address. With an account
/// that has AI, that goes straight on to the areas; otherwise to the key.
///
/// The first task is not a step of this route. The areas step makes a blank
/// task in the first area chosen, the route closes, and the real task page
/// opens with the companion's guide standing on it ([OnboardingTaskGuide]):
/// the user creates their first task where every later one is created.
///
/// A full-screen route (not a bottom sheet) keeps the in-panel back buttons
/// reliably hittable and gives the keyboard step room. `onDismiss` fires only
/// when the user backs out without connecting.
class OnboardingWelcomeModal {
  // Uninstantiable namespace — only the static [show] is ever used.
  new _(); // coverage:ignore-line

  /// Waits until the keystore has said who is signed in, so someone who is
  /// does not see the offer to sign in turn into another under their finger.
  /// A keystore that fails or takes too long must not hold up the welcome.
  static Future<void> _accountKnown(BuildContext context) async {
    final container = ProviderScope.containerOf(context, listen: false);
    if (!container.read(accountAvailableProvider)) return;
    try {
      await container
          .read(accountControllerProvider.future)
          .timeout(const Duration(seconds: 2));
    } on Object {
      // The welcome then offers to sign in.
    }
  }

  /// The welcome on screen, or the last one that was.
  static Route<void>? _route;

  /// Opens the welcome, unless one is open already: the launch opens it by
  /// itself, possibly just after the user did from Settings, and a second one
  /// would wait under the first and greet them again once they are done.
  static Future<void> show(
    BuildContext context, {
    required VoidCallback onDismiss,
    VoidCallback? onCompleted,
    OnboardingMetricsRepository? metrics,
    OnboardingHeroStyle heroStyle = OnboardingHeroStyle.constellation,
    DemoModeGateway? demoGateway,
  }) async {
    await _accountKnown(context);
    if (!context.mounted || (_route?.isActive ?? false)) return;
    final repo =
        metrics ??
        (getIt.isRegistered<OnboardingMetricsRepository>()
            ? getIt<OnboardingMetricsRepository>()
            : null);
    unawaited(repo?.recordEvent(OnboardingEventName.welcomeShown));

    InferenceProviderType? connectedType;
    // The blank first task the areas step made — carried out of the modal
    // route so its page can be opened once the modal has popped.
    String? createdTaskId;
    var resolutionRequested = false;
    // Set when the user chose "Explore with sample data" on the welcome
    // step: the modal pops and the demo world opens instead.
    var demoRequested = false;
    // Whether a tap outside the panel closes the flow: only on the welcome.
    // Past it, one stray click must not throw away a key or a recording.
    final outsideCloses = ValueNotifier<bool>(true);
    final dismissLabel = MaterialLocalizations.of(
      context,
    ).modalBarrierDismissLabel;
    final rootNavigator = Navigator.of(context, rootNavigator: true);

    await rootNavigator.push(
      _route = PageRouteBuilder<void>(
        // Transparent route + dim barrier: the app stays visible (dimmed)
        // behind the floating panel rather than being replaced by a solid
        // takeover. Tapping the dim barrier closes it, matching the app's
        // modal convention.
        opaque: false,
        barrierDismissible: true,
        barrierLabel: dismissLabel,
        barrierColor: Colors.black.withValues(alpha: 0.6),
        reverseTransitionDuration: MotionDurations.short4,
        pageBuilder: (routeContext, animation, _) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: MotionCurves.emphasizedDecelerate,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              // Escape skips, as a tap outside the panel does — through
              // the panel's own Scaffold, which would otherwise eat it.
              child: ModalEscapeScope(
                child: _OnboardingScaffold(
                  heroStyle: heroStyle,
                  outsideCloses: outsideCloses,
                  recordEvent: (name, {provider}) => unawaited(
                    repo?.recordEvent(name, provider: provider),
                  ),
                  // The connection succeeded (provider + models created) — record
                  // it now so it counts even if the user dismisses on the success
                  // beat; the route stays open to show that beat.
                  onConnected: (type) => connectedType = type,
                  // The areas step made the first task — remember its id and
                  // pop the modal; the task page is opened below once the
                  // modal route is gone.
                  onTaskCreated: (taskId) {
                    createdTaskId = taskId;
                    Navigator.of(routeContext).pop();
                  },
                  // The areas are written and the user asked for a
                  // resolution instead of a first task: the goal's guided
                  // setup is opened below once the modal route is gone.
                  onResolution: () {
                    resolutionRequested = true;
                    Navigator.of(routeContext).pop();
                  },
                  // Reached when the areas step is closed, or could not make
                  // the first task — finish onboarding.
                  onComplete: () => Navigator.of(routeContext).pop(),
                  onSkip: () => Navigator.of(routeContext).pop(),
                  // Demo entry: pop the modal; the demo world opens below,
                  // once the route is gone.
                  onExploreDemo: () {
                    demoRequested = true;
                    Navigator.of(routeContext).pop();
                  },
                ),
              ),
            ),
          );
        },
      ),
    );

    outsideCloses.dispose();

    if (demoRequested) {
      // Deliberately records NEITHER completed nor skipped: exploring the
      // demo must not retire the welcome, so it keeps offering itself when
      // the user returns to their real world. The shown-count bump the
      // caller recorded before opening stands — `recordShown` counts actual
      // displays by design, and this display genuinely happened.
      if (context.mounted) {
        await launchDemoEnter(context, gateway: demoGateway);
      }
      return;
    }

    if (connectedType != null) {
      // The user completed the essential setup (a provider + models were
      // created), so the front-door welcome has done its job -- let the caller
      // retire it permanently. Fires whether or not a first task was made;
      // the skip path below never reaches here.
      onCompleted?.call();
      unawaited(
        repo?.recordEvent(
          OnboardingEventName.providerConnected,
          provider: connectedType!.name,
        ),
      );
      // The first task is waiting: its page, with her guide on it, is opened
      // now that the modal route is gone.
      final taskId = createdTaskId;
      if (taskId != null) {
        openOnboardingCreatedTask(taskId);
      } else if (resolutionRequested) {
        beamToNamed(goalSetupPath);
      }
    } else {
      unawaited(repo?.recordEvent(OnboardingEventName.welcomeSkipped));
      onDismiss();
    }
  }
}

/// Lands the user on their blank first task once the onboarding modal has
/// popped. Deep-links through the app's canonical task route, which also
/// switches to the Tasks destination — the flow may have been launched from
/// anywhere (first run, or the Settings → Maintenance debug entry), and a bare
/// detail-stack push from another tab would open the task invisibly.
@visibleForTesting
void openOnboardingCreatedTask(String taskId) {
  beamToNamed('/tasks/$taskId');
}

/// Full-screen transparent canvas hosting the themed flow, centered + scrollable so the
/// keyboard step fits on small viewports.
class _OnboardingScaffold extends StatelessWidget {
  const new({
    required this.heroStyle,
    required this.outsideCloses,
    required this.recordEvent,
    required this.onConnected,
    required this.onTaskCreated,
    required this.onResolution,
    required this.onComplete,
    required this.onSkip,
    required this.onExploreDemo,
  });

  final OnboardingHeroStyle heroStyle;

  /// Whether a tap outside the panel closes the flow; the flow clears it
  /// once the welcome is left.
  final ValueNotifier<bool> outsideCloses;

  /// Records a funnel event from inside the flow.
  final void Function(OnboardingEventName name, {String? provider}) recordEvent;
  final void Function(InferenceProviderType) onConnected;
  final void Function(String taskId) onTaskCreated;
  final VoidCallback onResolution;
  final VoidCallback onComplete;
  final VoidCallback onSkip;
  final VoidCallback onExploreDemo;

  @override
  Widget build(BuildContext context) {
    // Transparent scaffold so the dim barrier (and the app behind it) shows
    // around the panel; the panel supplies its own themed surface.
    final mq = MediaQuery.of(context);
    final wide = mq.size.width >= 600;
    // The panel swallows its own taps (an opaque no-op tap) so tapping it never
    // reaches the surrounding dismiss layer. The scroll view around it fills the
    // screen and would otherwise absorb taps before they reach the route's modal
    // barrier, so the route's `barrierDismissible` alone never fired — instead an
    // explicit dismiss layer wraps the body and pops on a tap outside the panel
    // (matching the app's tap-outside-to-close convention).
    final panel = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: _OnboardingFlow(
        heroStyle: heroStyle,
        outsideCloses: outsideCloses,
        recordEvent: recordEvent,
        onConnected: onConnected,
        onTaskCreated: onTaskCreated,
        onResolution: onResolution,
        onComplete: onComplete,
        onSkip: onSkip,
        onExploreDemo: onExploreDemo,
      ),
    );

    final Widget content;
    if (wide) {
      // Desktop: a centred dialog capped at a comfortable width, every step
      // as tall as the window allows up to that of a phone.
      final spacing = context.designTokens.spacing;
      final margin = spacing.step6;
      content = SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(margin),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: OnboardingStageHeight(
                minHeight: (mq.size.height - mq.padding.vertical - 2 * margin)
                    .clamp(0, spacing.step13 * 5),
                child: panel,
              ),
            ),
          ),
        ),
      );
    } else {
      // Phone: the panel takes the screen below the status bar, flush to the
      // bottom edge — it covers the app's bottom navigation (no SafeArea
      // bottom inset, no horizontal margin). Every step is that tall, so
      // nothing but the tray's contents moves between them. The panel's own
      // content carries the bottom safe-area padding so controls clear the
      // home indicator while the surface still reaches the screen edge.
      content = Align(
        alignment: Alignment.bottomCenter,
        child: SingleChildScrollView(
          // The keyboard is not allowed to resize the route, so the room it
          // takes is added below the panel: the key field can then be
          // scrolled clear of it.
          padding: EdgeInsets.only(
            top: mq.padding.top,
            bottom: mq.viewInsets.bottom,
          ),
          child: OnboardingStageHeight(
            minHeight: mq.size.height - mq.padding.top,
            child: panel,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      // Tapping anywhere outside the panel closes the flow, the same as tapping
      // the dim barrier — `onSkip` pops the route and the post-pop logic records
      // skip vs. connected appropriately.
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (outsideCloses.value) onSkip();
        },
        child: content,
      ),
    );
  }
}

enum _FlowStep {
  welcome,
  account,
  connect,
  apiKey,
  category,
}

/// Internal step flow swapped with a crossfade + height animation. Owning
/// the step locally keeps the in-panel back buttons hittable.
class _OnboardingFlow extends ConsumerStatefulWidget {
  const new({
    required this.heroStyle,
    required this.outsideCloses,
    required this.recordEvent,
    required this.onConnected,
    required this.onTaskCreated,
    required this.onResolution,
    required this.onComplete,
    required this.onSkip,
    required this.onExploreDemo,
  });

  final OnboardingHeroStyle heroStyle;

  /// Set while the welcome is up, cleared once it is left.
  final ValueNotifier<bool> outsideCloses;

  /// Records a funnel event from inside the flow.
  final void Function(OnboardingEventName name, {String? provider}) recordEvent;
  final void Function(InferenceProviderType) onConnected;
  final void Function(String taskId) onTaskCreated;
  final VoidCallback onResolution;
  final VoidCallback onComplete;
  final VoidCallback onSkip;
  final VoidCallback onExploreDemo;

  @override
  ConsumerState<_OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<_OnboardingFlow> {
  _FlowStep _step = _FlowStep.welcome;
  late InferenceProviderType _type;

  /// Whether the user has left the welcome once: back on it, the companion
  /// waves again but does not repeat the promise.
  var _greeted = false;

  @override
  Widget build(BuildContext context) {
    // Each step is its own natural height (a bottom sheet on phones), and
    // AnimatedSize eases the height between steps so the transition is smooth
    // without forcing every step to the tallest one's height (which made the
    // shorter steps balloon to near-fullscreen).
    return AnimatedSize(
      duration: MotionDurations.medium4,
      curve: MotionCurves.emphasizedDecelerate,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: MotionDurations.medium4,
        switchInCurve: MotionCurves.emphasizedDecelerate,
        switchOutCurve: MotionCurves.emphasizedDecelerate,
        // Outgoing steps are pinned top at their own (loose) height — NOT
        // Positioned.fill, which would stretch a taller outgoing step into a
        // shorter incoming box and overflow it while the height eases.
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.topCenter,
          children: [
            for (final child in previousChildren)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                // Several steps (e.g. the welcome hero and the connect
                // page) run their own continuous particle-animation
                // backdrop. Left running, an outgoing step's backdrop
                // paints every frame right alongside the incoming step's —
                // twice the continuous custom-painting cost for the
                // duration of the crossfade, which is enough to visibly
                // stutter on slower renderers (the iOS Simulator's Metal
                // translation in particular). `TickerMode(enabled: false)`
                // freezes every ticker in the subtree (all
                // `AnimationController`s) the instant a step becomes
                // "previous" -- it still fades out via the outer
                // `AnimatedSwitcher`'s opacity animation, just on its last
                // painted frame instead of a live one.
                child: TickerMode(enabled: false, child: child),
              ),
            ?currentChild,
          ],
        ),
        child: _buildStep(),
      ),
    );
  }

  /// Moves to [step]; a tap outside the panel closes the flow only while
  /// the welcome is up.
  void _go(_FlowStep step) {
    widget.outsideCloses.value = step == _FlowStep.welcome;
    _step = step;
  }

  /// To the one key: straight from the welcome, or once signed in.
  void _toConnect() {
    setState(() {
      _greeted = true;
      _go(_FlowStep.connect);
    });
    widget.recordEvent(OnboardingEventName.providerModalShown);
  }

  /// Signing in, or what comes after it for someone signed in.
  Widget _accountPanel() => OnboardingAccountPanel(
    key: const ValueKey('onboarding-account'),
    onBack: () => setState(() => _go(_FlowStep.welcome)),
    onClose: widget.onSkip,
    onUseKey: _toConnect,
    onUseAccount: () {
      _type = InferenceProviderType.lotti;
      widget.onConnected(_type);
      setState(() => _go(_FlowStep.category));
    },
  );

  Widget _buildStep() {
    switch (_step) {
      case _FlowStep.welcome:
        final offersAccount = ref.watch(accountAvailableProvider);
        // Asking for a key could be asking for what the account already has.
        if (offersAccount &&
            ref.watch(accountControllerProvider).value != null) {
          return _accountPanel();
        }
        return OnboardingHeroPanel(
          key: const ValueKey('onboarding-welcome'),
          heroStyle: widget.heroStyle,
          // She is the welcome's hero, and its promise is her first line —
          // said once per modal.
          companion: OnboardingCompanion(
            beat: OnboardingCompanionBeat.welcome,
            line: _greeted
                ? null
                : onboardingCompanionWelcomeLine(
                    context.messages,
                    offersAccount: offersAccount,
                  ),
          ),
          // Straight to the one key: nothing optional stands between the
          // welcome and the step the first task depends on.
          onConnect: _toConnect,
          onEmail: offersAccount
              ? () => setState(() {
                  _greeted = true;
                  _go(_FlowStep.account);
                })
              : null,
          onSkip: widget.onSkip,
          onExploreDemo: widget.onExploreDemo,
        );
      case _FlowStep.account:
        return _accountPanel();
      case _FlowStep.connect:
        return OnboardingConnectPanel(
          key: const ValueKey('onboarding-connect'),
          // She recommends the one key to start with, in her bubble.
          companion: OnboardingCompanion(
            beat: OnboardingCompanionBeat.recommend,
            line: context.messages.onboardingConnectGuide,
          ),
          progress: const OnboardingProgress(done: 0, current: 1 / 3),
          onBack: () => setState(() => _go(_FlowStep.welcome)),
          onClose: widget.onSkip,
          onSelect: (type) => setState(() {
            _type = type;
            _go(_FlowStep.apiKey);
          }),
        );
      case _FlowStep.apiKey:
        return OnboardingApiKeyPanel(
          key: ValueKey('onboarding-apikey-${_type.name}'),
          type: _type,
          // She thinks while the key is checked, and takes the answer well
          // or badly.
          companion: (status) => OnboardingCompanion(
            beat: OnboardingCompanionBeat.ofKeyCheck(status),
          ),
          progress: const OnboardingProgress(done: 0, current: 2 / 3),
          onBack: () => setState(() => _go(_FlowStep.connect)),
          onClose: widget.onSkip,
          onConnected: () {
            // Provider + models are created — record the win and move on to
            // the areas, where she says so: no screen stands between the key
            // and the next thing to do just to be tapped away.
            widget.onConnected(_type);
            setState(() => _go(_FlowStep.category));
          },
        );
      case _FlowStep.category:
        return _OnboardingCategoryStep(
          key: const ValueKey('onboarding-category'),
          type: _type,
          // The areas are written and the first task is waiting in one of
          // them: the flow closes and its page opens.
          recordEvent: widget.recordEvent,
          onFirstTask: widget.onTaskCreated,
          onResolution: widget.onResolution,
          onDone: widget.onComplete,
        );
    }
  }
}

/// The category step: the user picks the life areas the just-connected provider
/// should power; on continue each selected area becomes a real category bound
/// to the provider's seeded inference profile (so it can actually run).
///
/// It is also where the connection is confirmed: she celebrates, and her
/// bubble opens with her first words ([onboardingFirstWords]) before it
/// explains the areas.
///
/// Continue then makes the blank first task in the first chosen area that
/// transcribes recordings and lets its agent act
/// ([OnboardingFirstTaskService]) and stands her guide on its page
/// ([showOnboardingTaskGuide]), so the flow can close onto the real task.
class _OnboardingCategoryStep extends ConsumerStatefulWidget {
  const new({
    required this.type,
    required this.recordEvent,
    required this.onFirstTask,
    required this.onResolution,
    required this.onDone,
    super.key,
  });

  final InferenceProviderType type;

  /// Records a funnel event; handed on to the first task's guide, which
  /// outlives this flow.
  final void Function(OnboardingEventName name, {String? provider}) recordEvent;

  /// Invoked with the blank first task's id once the areas are written and
  /// the task is waiting in the first of them — the flow closes onto its
  /// page.
  final void Function(String taskId) onFirstTask;

  /// Invoked once the areas are written when the user chose *Make a
  /// resolution* over a first task — the flow closes onto the goal's guided
  /// setup.
  final VoidCallback onResolution;

  /// Invoked by the step's close button, and when the step completes with no
  /// first task (no chosen area it can be guided in, or the task could not
  /// be written) — just pops the modal back to the app.
  final VoidCallback onDone;

  @override
  ConsumerState<_OnboardingCategoryStep> createState() =>
      _OnboardingCategoryStepState();
}

class _OnboardingCategoryStepState
    extends ConsumerState<_OnboardingCategoryStep> {
  final _selected = <String>{};
  final _custom = <OnboardingCategoryOption>[];
  var _busy = false;

  // Starter colours for the created categories (category colours are data the
  // user can recolour later, not design tokens).
  static const _palette = [
    '#5ED4B7',
    '#4285F4',
    '#FF7043',
    '#AB47BC',
    '#66BB6A',
    '#FFA726',
  ];

  List<OnboardingCategoryOption> _options(AppLocalizations m) => [
    OnboardingCategoryOption(
      label: m.onboardingCategoryWork,
      icon: LottiIcons.work,
    ),
    OnboardingCategoryOption(
      label: m.onboardingCategoryFitness,
      icon: LottiIcons.fitness,
    ),
    OnboardingCategoryOption(
      label: m.onboardingCategoryFamily,
      icon: LottiIcons.home,
    ),
    OnboardingCategoryOption(
      label: m.onboardingCategoryFriends,
      icon: LottiIcons.people,
    ),
    ..._custom,
  ];

  void _toggle(String label) => setState(() {
    if (!_selected.remove(label)) _selected.add(label);
  });

  Future<void> _addOwn() async {
    final controller = TextEditingController();
    final material = MaterialLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.messages.onboardingCategoryAddOwn),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(material.cancelButtonLabel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(material.okButtonLabel),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty || !mounted) return;
    setState(() {
      if (_options(context.messages).every((o) => o.label != name)) {
        _custom.add(
          OnboardingCategoryOption(
            label: name,
            icon: LottiIcons.label,
          ),
        );
      }
      _selected.add(name);
    });
  }

  /// Writes the chosen areas, then ends the flow: on the blank first task,
  /// or with [resolution] on the goal's guided setup.
  Future<void> _continue(
    List<OnboardingCategoryOption> options, {
    bool resolution = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final loggingService = ref.read(loggingServiceProvider);
    try {
      final repository = ref.read(categoryRepositoryProvider);
      // Read before the await gaps, like everything else taken from `ref`.
      final firstTasks = ref.read(onboardingFirstTaskServiceProvider);
      final guides = ref.read(taskPageGuideProvider.notifier);
      // The guide outlives this step, so it is handed the recorder itself
      // rather than a closure reading `widget` off a disposed state.
      final recordEvent = widget.recordEvent;
      final profileId = onboardingSeededProfileId(widget.type);
      // Resolved before the await gap so no BuildContext is touched afterwards.
      final providerName = onboardingProviderName(
        context.messages,
        widget.type,
      );
      final chosen = options.where((o) => _selected.contains(o.label)).toList();

      // Category names are UNIQUE across *all* rows in the database —
      // including soft-deleted, private-hidden, and archived ones — so the
      // duplicate check must consult the unfiltered set: a visible-only fetch
      // would miss rows that still trip the constraint and make Continue die
      // with an opaque error.
      final existing = await repository.getAllCategoriesIncludingHidden();

      // The areas a guided first task can go in: where a recording is
      // transcribed and the area's agent may act on it without being asked.
      // An area the user switched either off in stays theirs, and is no
      // place to promise "say it and it becomes a task".
      final guidable = <String>[];
      void consider(CategoryDefinition area) {
        final transcribes = area.automaticInferenceEnabled ?? false;
        final agentAllowed = area.automaticAgentWakesEnabled ?? true;
        if (transcribes && agentAllowed) guidable.add(area.id);
      }

      for (var i = 0; i < chosen.length; i++) {
        final label = chosen[i].label;
        final match = existing
            .where((c) => c.name.toLowerCase() == label.toLowerCase())
            .firstOrNull;
        if (match != null) {
          // Reuse the existing category, made fit for its new job: resurrect
          // a soft-deleted row, un-archive an inactive one (the first task
          // must land somewhere the user's task views can show), and bind the
          // just-seeded inference profile so the first task's recording can
          // actually be transcribed and worked on — the whole point of the
          // area the user just picked.
          // Laura becomes the default task-agent template only when no
          // template is bound yet: a user-chosen template must survive.
          // `private` is deliberately left untouched: flipping it would
          // expose content the user chose to hide.
          var reusable = match.copyWith(deletedAt: null, active: true);
          if (profileId != null) {
            reusable = reusable.copyWith(defaultProfileId: profileId);
            if (reusable.defaultTemplateId == null) {
              reusable = reusable.copyWith(defaultTemplateId: lauraTemplateId);
            }
            // Turning automation on here is safe only for a category that
            // never decided: an explicit `false` is the user having switched
            // it off, and silently flipping that back is exactly the implicit
            // enablement the per-category opt-in exists to prevent.
            if (reusable.automaticInferenceEnabled == null) {
              reusable = reusable.copyWith(automaticInferenceEnabled: true);
            }
          }
          final reused = await repository.updateCategory(reusable);
          consider(reused);
          continue;
        }
        // Laura rides along with the profile so the first task (and every
        // later task in this area) gets a task agent auto-assigned — the
        // template only makes sense with a profile that can actually run it.
        final category = await repository.createCategory(
          name: label,
          color: _palette[i % _palette.length],
          defaultProfileId: profileId,
          defaultTemplateId: profileId != null ? lauraTemplateId : null,
          // Automatic transcription and image analysis are opt-in per
          // category, and default to off everywhere else. Onboarding is the
          // one place where the user has just connected a provider and picked
          // these areas on purpose, so the areas it creates start with
          // automation on — otherwise the flow goes on to teach "speak and it
          // transcribes" and the app stops doing it the next day. Consent is
          // the connect-and-choose gesture, not the capture that follows.
          // Null (⇒ off) without a profile: nothing could run anyway.
          automaticInferenceEnabled: profileId != null ? true : null,
        );
        consider(category);
      }

      // Closed while the areas were being written: the flow above is gone,
      // and there is no step to advance.
      if (!mounted) return;
      await _defaultToConnectedProfile(profileId);
      if (!mounted) return;
      if (resolution) {
        widget.onResolution();
        return;
      }
      // The first task waits in the first chosen area it can be guided in —
      // its page says which, and moves it in a tap. None, when every chosen
      // area is one the user had switched automation off in: the flow then
      // ends on the areas, with nothing promised that cannot happen.
      final area = guidable.firstOrNull;
      final first = area == null
          ? null
          : await firstTasks.createFirstTask(categoryId: area);
      if (!mounted) return;
      if (first != null) {
        // Her guide is on the page before it opens, so the page never
        // paints without her and then makes room. Not on a task whose
        // agent could not be assigned: nothing would name it, and the
        // page's own first-run block offers the agent there instead.
        if (first.hasAgent) {
          showOnboardingTaskGuide(
            guides,
            taskId: first.task.meta.id,
            onEvent: (event) => recordEvent(event, provider: providerName),
          );
        }
        widget.onFirstTask(first.task.meta.id);
      } else {
        // No task to open — finish, with the key and the areas kept.
        widget.onDone();
      }
    } catch (error, stackTrace) {
      // A category write failure must not die silently under the Continue
      // button — log it so a field failure is diagnosable, and surface a toast
      // so the user knows to retry.
      loggingService.captureException(
        error,
        domain: 'ONBOARDING',
        subDomain: 'OnboardingCategoryStep.createCategories',
        stackTrace: stackTrace,
      );
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.commonError,
        );
      }
    } finally {
      // Release the lock if a repository write threw. On success the modal has
      // already popped (widget unmounted), so guard with mounted.
      if (mounted) setState(() => _busy = false);
    }
  }

  /// What has no profile of its own (a goal's guided setup, the chat) runs
  /// on the Settings default, which nothing but the user sets. The provider
  /// just connected is that choice until they make another: it is taken only
  /// while no default is chosen, and a failure leaves the areas as written.
  Future<void> _defaultToConnectedProfile(String? profileId) async {
    if (profileId == null) return;
    final configs = ref.read(aiConfigRepositoryProvider);
    final chosen = ref.read(defaultInferenceProfileControllerProvider.notifier);
    final loggingService = ref.read(loggingServiceProvider);
    try {
      if (await configs.getDefaultProfileId() != null) return;
      await chosen.selectProfile(profileId);
    } on Object catch (error, stackTrace) {
      loggingService.captureException(
        error,
        domain: 'ONBOARDING',
        subDomain: 'OnboardingCategoryStep.defaultProfile',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final options = _options(messages);
    final firstWords = onboardingFirstWords(
      context,
      ref,
      profileId: onboardingSeededProfileId(widget.type),
    );
    // One bubble, said as one line: that the key worked, then what to do.
    final line = '${firstWords.line} ${messages.onboardingCategoryExplanation}';
    return OnboardingCategoryView(
      companion: OnboardingCompanion(
        beat: OnboardingCompanionBeat.areas,
        // Said once it is known which voice says it; the bubble shows it
        // meanwhile.
        line: firstWords.settled ? line : null,
        cloudVoice: firstWords.voice,
      ),
      progress: const OnboardingProgress(done: 1, current: 0.5),
      // Not while the areas are being written: they would land with no step
      // left to hand them to.
      onClose: _busy ? null : widget.onDone,
      title: messages.onboardingCategoryTitle,
      explanation: line,
      // Named as on the welcome's list of the three things — and, while
      // nothing is picked, saying what Continue needs, beside the chips.
      caption: _selected.isEmpty
          ? messages.onboardingCategoryPickOne
          : messages.onboardingWelcomeStepAreas,
      whyLabel: messages.onboardingCategoryWhy,
      continueLabel: messages.onboardingCategoryContinue,
      addOwnLabel: messages.onboardingCategoryAddOwn,
      options: options,
      selected: _selected,
      onToggle: _toggle,
      onWhy: _explainWhy,
      onAddOwn: _addOwn,
      onContinue: () => _continue(options),
      resolutionLabel: messages.onboardingCategoryResolution,
      onResolution: () => _continue(options, resolution: true),
    );
  }

  Future<void> _explainWhy() async {
    final messages = context.messages;
    final material = MaterialLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(messages.onboardingCategoryWhy),
        content: Text(
          messages.onboardingCategoryWhyDetail(
            onboardingProviderName(messages, widget.type),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(material.okButtonLabel),
          ),
        ],
      ),
    );
  }
}
