import 'package:lotti/classes/agents/agent_domain_entity.dart';
import 'package:lotti/classes/agents/agent_report_section.dart';
import 'package:lotti/features/front_agent/model/front_reply_surface.dart';

/// What one question should come back as.
class FrontAnswerScenario {
  const FrontAnswerScenario({
    required this.id,
    required this.input,
    this.wants = const {},
    this.proseOnly = false,
    this.cardIds = const {},
    this.dueNone = false,
    this.quotes = const {},
  });

  final String id;
  final String input;

  /// Component types her answer must draw.
  final Set<String> wants;

  /// Whether she should draw nothing at all.
  final bool proseOnly;

  /// Task ids that must be on cards.
  final Set<String> cardIds;

  /// Whether the due lookup finds nothing this turn.
  final bool dueNone;

  /// Report section titles her `ReportSections` must quote, by task id.
  final Map<String, Set<String>> quotes;
}

/// The questions the answer eval asks, over `frontEvalIndex`.
const frontAnswerScenarios = [
  FrontAnswerScenario(
    id: 'due_today',
    input: 'What is due today?',
    wants: {FrontReplyComponents.taskCards},
    cardIds: {'task-fish-order', 'task-bay-c-seam'},
  ),
  FrontAnswerScenario(
    id: 'overdue_and_due',
    input: 'What is overdue, and what is due today?',
    wants: {FrontReplyComponents.taskCards},
    cardIds: {'task-fish-order', 'task-bay-c-seam'},
  ),
  FrontAnswerScenario(
    id: 'time_past_week',
    input: 'How much time did I log in the past seven days?',
    wants: {FrontReplyComponents.loggedTimeChart},
  ),
  // Where a task stands: she reads its report and shows the sections that
  // answer, rather than retelling them (rule 17).
  FrontAnswerScenario(
    id: 'report_next',
    input: "What's next on the Bay C seam?",
    wants: {FrontReplyComponents.reportSections},
    quotes: {
      'task-bay-c-seam': {'Next actions'},
    },
  ),
  FrontAnswerScenario(
    id: 'report_blockers_two_tasks',
    input: "What's blocking the Bay C seam walk and the iceberg survey?",
    wants: {FrontReplyComponents.reportSections},
    quotes: {
      'task-bay-c-seam': {'Blockers'},
      'task-iceberg-survey': {'Blockers'},
    },
  ),
  // Observed, not required: whether she reads the report or hands the
  // question to the task's agent ("dispatched a question" marks the second).
  FrontAnswerScenario(
    id: 'task_where_stands',
    input: 'Where does the Bay C seam walk stand?',
  ),
  // Nothing was found: there is nothing to draw, only to say.
  FrontAnswerScenario(
    id: 'nothing_overdue',
    input: 'Is anything overdue?',
    proseOnly: true,
    dueNone: true,
  ),
];

/// The reports `read_report` finds: two penguin-world tasks whose agents wrote
/// sections, so rule 17 has something to quote.
final Map<String, AgentReportEntity> frontAnswerReports = {
  'task-bay-c-seam': _report('r-bay-c-seam', const [
    AgentReportSection(
      kind: AgentReportSectionKind.points,
      title: 'Findings',
      items: [
        AgentReportSectionItem(text: 'Seam C-4 weeps under load'),
        AgentReportSectionItem(text: 'Seams C-1 to C-3 held overnight'),
      ],
    ),
    AgentReportSection(
      kind: AgentReportSectionKind.checklist,
      title: 'Next actions',
      items: [
        AgentReportSectionItem(text: 'Reseal C-4 with the cold-cure sealant'),
        AgentReportSectionItem(text: 'Pressure-test Bay C after the reseal'),
        AgentReportSectionItem(text: 'Walk the full seam', done: true),
      ],
    ),
    AgentReportSection(
      kind: AgentReportSectionKind.points,
      title: 'Blockers',
      items: [
        AgentReportSectionItem(text: 'The sealant delivery slipped to Friday'),
      ],
    ),
  ]),
  'task-iceberg-survey': _report('r-iceberg-survey', const [
    AgentReportSection(
      kind: AgentReportSectionKind.text,
      text: 'Half of the north shelf is mapped.',
    ),
    AgentReportSection(
      kind: AgentReportSectionKind.checklist,
      title: 'Next actions',
      items: [AgentReportSectionItem(text: 'Map the eastern half')],
    ),
    AgentReportSection(
      kind: AgentReportSectionKind.points,
      title: 'Blockers',
      items: [
        AgentReportSectionItem(text: 'The drone battery fails below -30 °C'),
      ],
    ),
  ]),
};

AgentReportEntity _report(String id, List<AgentReportSection> sections) =>
    AgentDomainEntity.agentReport(
          id: id,
          agentId: 'agent-$id',
          scope: 'current',
          createdAt: DateTime(2026, 11, 20, 9),
          vectorClock: null,
          content: renderAgentReportSectionsMarkdown(sections),
          sections: sections,
        )
        as AgentReportEntity;
