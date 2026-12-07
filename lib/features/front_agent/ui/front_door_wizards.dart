import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/daily_os_next/state/day_planner_chat_controller.dart';
import 'package:lotti/features/daily_os_next/ui/daily_os_next_routes.dart';
import 'package:lotti/features/projects/ui/widgets/project_create_modal.dart';
import 'package:lotti/services/nav_service.dart';
import 'package:material_ui/material_ui.dart';

/// The ways out of a door that open another feature's own form with the
/// user's words in it. The form is where the user confirms; the door only
/// records what came of it. Each is a provider, so the pane can be tested
/// without the form behind it.

/// Takes [words] the user told the companion about today into today's
/// planning chat; resolves the day the words went to.
typedef FrontDayPlanner = Future<DateTime?> Function(String words);

/// The day door's tap: the words are said in today's planning chat, which
/// opens beside the day — the planner drafts or proposes from them there,
/// and the plan changes only when the user accepts (decision 1).
final frontDayPlannerProvider = Provider<FrontDayPlanner>(
  (ref) => (words) async {
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    // Not awaited: the turn takes a planner wake. A failure stays in the
    // chat's state, which offers Retry there.
    ref
        .read(dayPlannerChatControllerProvider(today).notifier)
        .sendText(words)
        .ignore();
    beamToNamed(dailyOsNextRoutePath(DailyOsNextRouteTarget.plan, today));
    return today;
  },
  name: 'frontDayPlannerProvider',
);

/// Opens the project form with [words] as its title; resolves the id of
/// the project it created, or null when the user closed it.
typedef FrontNewProject = Future<String?> Function(
  BuildContext context,
  String words,
);

/// The inbox's "New project" way: the project form, titled with the words.
final frontNewProjectProvider = Provider<FrontNewProject>(
  (ref) => (context, words) async {
    final project = await showProjectCreateModal(
      context: context,
      initialTitle: words,
    );
    return project?.meta.id;
  },
  name: 'frontNewProjectProvider',
);
