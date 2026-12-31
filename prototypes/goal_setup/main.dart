/// Four playable ways to set up a goal, for steering a decision. Not part of
/// the app: nothing under `lib/` knows this folder, and it is started by
/// itself:
///
/// ```sh
/// fvm flutter run -d macos -t prototypes/goal_setup/main.dart
/// ```
library;

import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/cards/design_system_section_card.dart';
import 'package:lotti/features/design_system/components/chips/design_system_chip.dart';
import 'package:lotti/features/design_system/components/toggles/design_system_toggle.dart';
import 'package:lotti/features/design_system/theme/design_system_theme.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';
import 'route_pick.dart';
import 'route_say.dart';
import 'route_talk.dart';
import 'session.dart';

void main() => runApp(const GoalSetupPrototype());

class GoalSetupPrototype extends StatelessWidget {
  const new({this.home = const Launcher(), super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Goal setup, four ways',
    debugShowCheckedModeBanner: false,
    theme: DesignSystemTheme.light(),
    darkTheme: DesignSystemTheme.dark(),
    themeMode: ThemeMode.dark,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: const [Locale('en')],
    home: home,
  );
}

const List<
  ({
    String line,
    String name,
    Widget Function(Session session, {Key? key}) open,
  })
>
_routes = [
  (
    name: 'Talk it through',
    line: 'The coach asks one thing at a time. The plan comes at the end.',
    open: TalkRoute.new,
  ),
  (
    name: 'Pick and fit',
    line: 'Start from a ready-made habit. Nothing leaves the phone.',
    open: PickRoute.new,
  ),
  (
    name: 'Say it once',
    line: 'One sentence, then one page that shows what became of your words.',
    open: SayRoute.new,
  ),
  (
    name: 'Say it or pick it',
    line: 'Your own words or a ready-made habit, on the same page.',
    open: SayRoute.withShelf,
  ),
];

class Launcher extends StatefulWidget {
  const new({super.key});

  @override
  State<Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<Launcher> {
  int _example = 0;
  bool _returning = true;
  bool _coachFails = false;

  /// The setup that was left before it was started, to go on with.
  ({Session session, int route})? _left;

  Future<void> _open(int route, {Session? session}) async {
    final playing =
        session ??
        Session(
          example: _example,
          returning: _returning,
          coachFails: _coachFails,
        );
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _routes[route].open(playing)),
    );
    if (!mounted) return;
    setState(() {
      final unfinished =
          playing.phone.goal == null && playing.plan.habits.isNotEmpty;
      _left = unfinished ? (session: playing, route: route) : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.designTokens.spacing;
    return ProtoPage(
      title: 'Prototype with invented data. No model, nothing is sent.',
      children: [
        const Heading('Four ways to set up a goal'),
        const Gap(),
        if (_left case final left?) ...[
          DesignSystemButton(
            label: 'Go on with “${left.session.plan.title}”',
            size: DesignSystemButtonSize.large,
            fullWidth: true,
            onPressed: () => _open(left.route, session: left.session),
          ),
          const Gap(),
        ],
        for (final (index, route) in _routes.indexed) ...[
          DesignSystemSectionCard(
            key: ValueKey('route-$index'),
            onTap: () => _open(index),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(route.name, style: context.strong),
                      Text(route.line, style: context.quiet),
                    ],
                  ),
                ),
                const Icon(LottiIcons.chevronRight, size: IconSizes.m),
              ],
            ),
          ),
          const Gap(3),
        ],
        const Gap(),
        Text('What the microphone hears', style: context.strong),
        const Gap(3),
        Wrap(
          spacing: spacing.step3,
          runSpacing: spacing.step3,
          children: [
            for (final (index, example) in examples.indexed)
              DesignSystemChip(
                label: example.name,
                selected: index == _example,
                size: DesignSystemChipSize.pillTouch,
                onPressed: () => setState(() => _example = index),
              ),
          ],
        ),
        const Gap(3),
        Text('“${examples[_example].says.first}”', style: context.quiet),
        const Gap(6),
        DesignSystemToggle(
          label: 'Phone already has habits and numbers',
          value: _returning,
          onChanged: (value) => setState(() => _returning = value),
        ),
        const Gap(3),
        DesignSystemToggle(
          label: 'Coach is out of reach the first time',
          value: _coachFails,
          onChanged: (value) => setState(() => _coachFails = value),
        ),
      ],
    );
  }
}
