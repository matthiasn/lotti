import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/demo/ai/demo_ai_gate.dart';
import 'package:lotti/features/demo/state/demo_mode_gateway.dart';
import 'package:lotti/features/demo/ui/demo_entry_launcher.dart';
import 'package:lotti/features/demo/ui/demo_exit_sheet.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/features/design_system/components/lists/design_system_list_item.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/onboarding/ui/demo_ai_setup_sheet.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:lotti/widgets/pages/sliver_box_adapter_page.dart';
import 'package:lotti/widgets/settings/settings_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Settings → Demo world on a phone: [DemoSettingsBody] under a title.
class DemoSettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SliverBoxAdapterPage(
    title: context.messages.demoBannerLabel,
    showBackButton: true,
    child: const DemoSettingsBody(),
  );
}

/// The way into the demo world for anyone whose journal is no longer empty,
/// and the place to leave, reset or delete it.
///
/// It is part of onboarding, not of the demo feature, because it opens the
/// [DemoAiSetupSheet].
///
/// The rows resolve their [DemoModeGateway] from the ambient
/// `ProfileSwitcherScope`; hosts without one (bare tests) show nothing unless
/// [demoGateway] is injected.
class DemoSettingsBody extends ConsumerStatefulWidget {
  const new({this.demoGateway, super.key});

  /// Test seam; production resolves via the ambient `ProfileSwitcherScope`.
  final DemoModeGateway? demoGateway;

  @override
  ConsumerState<DemoSettingsBody> createState() => _DemoSettingsBodyState();
}

class _DemoSettingsBodyState extends ConsumerState<DemoSettingsBody> {
  late final DomainLogger _logger;
  DemoModeGateway? _gateway;
  var _gatewayResolved = false;
  Future<bool>? _demoExists;

  @override
  void initState() {
    super.initState();
    _logger = ref.read(domainLoggerProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_gatewayResolved) return;
    _gatewayResolved = true;
    _gateway = widget.demoGateway ?? maybeDemoModeGatewayOf(context);
    _demoExists = _gateway?.demoProfileExists();
  }

  Future<void> _resetDemo(DemoModeGateway gateway) async {
    final confirmed = await showConfirmationModal(
      context: context,
      message: context.messages.demoSettingsResetConfirm,
      confirmLabel: context.messages.demoSettingsResetTitle,
    );
    if (!confirmed || !mounted) return;
    // Ends INSIDE the freshly seeded demo world (a generation switch), so
    // no completion toast is possible — the reseeded world is the
    // confirmation.
    await launchDemoReset(context, gateway: gateway);
  }

  Future<void> _deleteDemo(DemoModeGateway gateway) async {
    final confirmed = await showConfirmationModal(
      context: context,
      message: context.messages.demoSettingsDeleteConfirm,
      confirmLabel: context.messages.demoSettingsDeleteTitle,
    );
    if (!confirmed || !mounted) return;
    try {
      await gateway.deleteDemo();
    } catch (exception, stackTrace) {
      _logger.error(
        LogDomain.general,
        exception,
        stackTrace: stackTrace,
        subDomain: 'demoSettingsDelete',
      );
      if (mounted) {
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.demoDeleteFailedToast,
        );
      }
      return;
    }
    if (!mounted) return;
    context.showToast(
      tone: DesignSystemToastTone.success,
      title: context.messages.demoSettingsDeleteToast,
    );
    setState(() {
      _demoExists = gateway.demoProfileExists();
    });
  }

  List<DesignSystemListItem> _demoRows(
    BuildContext context,
    DsTokens tokens, {
    required DemoModeGateway gateway,
    required bool demoExists,
    required bool? realAiAvailable,
  }) {
    final m = context.messages;
    if (gateway.isDemoActive) {
      return [
        // Advanced: enable real AI inside the demo. While no real provider
        // exists the row opens the guided setup; once one does it becomes a
        // status row. Hidden while availability is still resolving (null) —
        // a row must not claim either state it cannot know yet.
        if (realAiAvailable != null)
          if (realAiAvailable)
            DesignSystemListItem(
              title: m.demoSettingsRealAiTitle,
              subtitle: m.demoSettingsRealAiActiveSubtitle,
              leading: const SettingsIcon(icon: LottiIcons.confirmCircled),
              showDivider: true,
              dividerIndent: SettingsIcon.dividerIndent(tokens),
            )
          else
            DesignSystemListItem(
              title: m.demoSettingsRealAiTitle,
              subtitle: m.demoSettingsRealAiSubtitle,
              leading: const SettingsIcon(icon: LottiIcons.aiSpark),
              trailing: SettingsIcon.trailingChevron(tokens),
              showDivider: true,
              dividerIndent: SettingsIcon.dividerIndent(tokens),
              onTap: () => DemoAiSetupSheet.show(context),
            ),
        DesignSystemListItem(
          title: m.demoSettingsExitTitle,
          leading: const SettingsIcon(icon: LottiIcons.signOut),
          showDivider: true,
          dividerIndent: SettingsIcon.dividerIndent(tokens),
          onTap: () => showDemoExitSheet(context, gateway: gateway),
        ),
        DesignSystemListItem(
          title: m.demoSettingsResetTitle,
          leading: const SettingsIcon(icon: LottiIcons.replay),
          dividerIndent: SettingsIcon.dividerIndent(tokens),
          onTap: () => _resetDemo(gateway),
        ),
      ];
    }
    return [
      DesignSystemListItem(
        title: demoExists ? m.demoSettingsResumeTitle : m.demoSettingsTryTitle,
        subtitle: m.demoSettingsInsideSubtitle,
        subtitleMaxLines: null,
        leading: const SettingsIcon(icon: LottiIcons.science),
        showDivider: demoExists,
        dividerIndent: SettingsIcon.dividerIndent(tokens),
        onTap: () => launchDemoEnter(context, gateway: gateway),
      ),
      if (demoExists) ...[
        DesignSystemListItem(
          title: m.demoSettingsResetTitle,
          leading: const SettingsIcon(icon: LottiIcons.replay),
          showDivider: true,
          dividerIndent: SettingsIcon.dividerIndent(tokens),
          onTap: () => _resetDemo(gateway),
        ),
        DesignSystemListItem(
          title: m.demoSettingsDeleteTitle,
          leading: const SettingsIcon(icon: LottiIcons.delete),
          dividerIndent: SettingsIcon.dividerIndent(tokens),
          onTap: () => _deleteDemo(gateway),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final gateway = _gateway;
    if (gateway == null) return const SizedBox.shrink();
    final tokens = context.designTokens;
    // Only resolved while the demo is active — outside it the row never
    // shows, so the AI config database is never touched from here.
    final realAiAvailable = gateway.isDemoActive
        ? ref.watch(demoRealAiAvailableProvider).value
        : null;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacing.step4),
      child: FutureBuilder<bool>(
        future: _demoExists,
        builder: (context, snapshot) => DesignSystemGroupedList(
          children: _demoRows(
            context,
            tokens,
            gateway: gateway,
            demoExists: snapshot.data ?? false,
            realAiAvailable: realAiAvailable,
          ),
        ),
      ),
    );
  }
}
