import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/tools/tool_result_pager.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/agents/workflow/task_agent_report_policy.dart';
import 'package:lotti/features/agents/workflow/task_observation_contract.dart';

/// Tools for planning, attention negotiation, reporting, and observations:
/// the related-task search, the drill-down into a linked or found task
/// (TL;DR or full report), attention requests, report
/// publishing, suggestion retraction, recording private observations, and
/// flagging a request the agent could not meet.
final taskPlanningTools = <AgentToolDefinition>[
  const AgentToolDefinition(
    name: TaskAgentToolNames.findRelatedTasks,
    description:
        'Search, by meaning, for existing tasks that a note of this task '
        'talks about — earlier work, a blocker, a duplicate, the task this '
        'one follows up on. Call it only when the task or its log actually '
        'refers to other work; do not search speculatively. Answers with up '
        'to five tasks (id, title, status and the one-line summary of their '
        'own agent), nearest first; tasks already in Linked Tasks are left '
        'out. Use what it returns to judge whether a link is warranted, and '
        'propose one with link_task; get_task_tldr and get_task_report read '
        'a returned task deeper.',
    parameters: {
      'type': 'object',
      'properties': {
        'query': {
          'type': 'string',
          'description':
              'What the note says about the other work, in the words of the '
              'note — e.g. "the radio relay repair", "last year\'s census '
              'export". Not the relationship word itself.',
        },
      },
      'required': ['query'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.getTaskTldr,
    description:
        "Read another task's TL;DR — the short summary its own agent wrote. "
        'Only for a task listed in Linked Tasks or returned by '
        'find_related_tasks in this wake. Use it when the one-liner is not '
        'enough to tell whether, or how, this task relates to it; most wakes '
        'need neither this nor get_task_report.',
    parameters: {
      'type': 'object',
      'properties': {
        'cursor': continuationParameter,
        'taskId': {
          'type': 'string',
          'description':
              'The id of a task in Linked Tasks, or one find_related_tasks '
              'returned in this wake.',
        },
      },
      'required': ['taskId'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.getTaskReport,
    description:
        "Read another task's whole latest report, written by its own agent. "
        'Only for a task listed in Linked Tasks or returned by '
        'find_related_tasks in this wake. Reports are long: call it only when '
        'the TL;DR (get_task_tldr) is not enough — for example to follow a '
        'blocker or reuse a decision recorded there.',
    parameters: {
      'type': 'object',
      'properties': {
        'cursor': continuationParameter,
        'taskId': {
          'type': 'string',
          'description':
              'The id of a task in Linked Tasks, or one find_related_tasks '
              'returned in this wake.',
        },
      },
      'required': ['taskId'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.requestAttention,
    description:
        'Ask the day planner to reserve attention/time for this task. '
        'Use a specific scheduling request or concrete evidence that work '
        'needs planner time soon. A priority, estimate, or deadline field '
        'and edits to those fields are not by themselves scheduling intent. '
        'Do not expand a metadata-only request into a time reservation. '
        'A new investigation or checklist follow-up alone does not require '
        'planner time soon: without evidence of timing urgency or an explicit '
        'reservation request, leave that work on the task. Never invent a deadline '
        'or time window to justify planner attention. '
        'For example, "Set P1, due Friday, estimate two hours" requests '
        'field edits only; it does not request this tool. "Reserve two hours '
        'on Friday" is a separate scheduling request that does. '
        'Make a concrete evidence-backed claim, not a generic bid for every '
        'open task. Check the '
        'Attention Requests section in the task context first and do not '
        'repeat an equivalent active request.',
    parameters: {
      'type': 'object',
      'properties': {
        'title': {
          'type': 'string',
          'description':
              'Short planner-facing label. Omit to use the task title.',
        },
        'requestedMinutes': {
          'type': 'integer',
          'minimum': 1,
          'maximum': 1440,
          'description': 'Minutes of planner time requested for the task.',
        },
        'impact': {
          'type': 'integer',
          'minimum': 1,
          'maximum': 5,
          'description':
              'How valuable it is to schedule this task now, 1 low to 5 high.',
        },
        'urgency': {
          'type': 'integer',
          'minimum': 1,
          'maximum': 5,
          'description': 'How time-sensitive the request is, 1 low to 5 high.',
        },
        'energyFit': {
          'type': 'string',
          'enum': ['low', 'neutral', 'high'],
          'description':
              'Energy level needed for a good slot: low, neutral, or high.',
        },
        'earliestStart': {
          'type': 'string',
          'description':
              'Optional earliest acceptable ISO-8601 start time/date.',
        },
        'latestEnd': {
          'type': 'string',
          'description': 'Optional latest acceptable ISO-8601 end time/date.',
        },
        'deadline': {
          'type': 'string',
          'description':
              'Optional hard or meaningful ISO-8601 deadline for the work.',
        },
        'nextReviewAt': {
          'type': 'string',
          'description':
              'Optional ISO-8601 time when the planner should reconsider.',
        },
        'scopeKind': {
          'type': 'string',
          'enum': ['day', 'dateRange', 'deadline', 'recurrence'],
          'description':
              'Optional explicit planning scope. Usually omit and let the '
              'tool infer it from latestEnd/deadline.',
        },
        'rationale': {
          'type': 'string',
          'description':
              'Brief evidence-backed reason the planner should consider it.',
        },
      },
      'required': [
        'requestedMinutes',
        'impact',
        'urgency',
        'energyFit',
        'rationale',
      ],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.resolveAttentionRequest,
    description:
        "Resolve one of this task agent's own active attention requests "
        'when it is no longer an accurate planner ask. Use this after '
        'checking the Attention Requests section. If the task is done, mark '
        'the request satisfied. If the task no longer needs calendar time, '
        'withdraw it. If the task still needs attention but the ask changed, '
        'call request_attention with the new concrete ask instead; that '
        'supersedes the old own request.',
    parameters: {
      'type': 'object',
      'properties': {
        'requestId': {
          'type': 'string',
          'description':
              'The active attention request id from the Attention Requests '
              'section. Must belong to this task agent.',
        },
        'status': {
          'type': 'string',
          'enum': [
            'withdrawn',
            'satisfied',
            'partiallySatisfied',
            'deferred',
          ],
          'description':
              'How to resolve the active request: withdrawn when no time is '
              'needed, satisfied when completed by actual work, '
              'partiallySatisfied when some need remains, or deferred when '
              'it should be reconsidered later.',
        },
        'reason': {
          'type': 'string',
          'minLength': 1,
          'maxLength': 500,
          'description':
              'One concise evidence-backed sentence explaining why the '
              'request is being resolved.',
        },
        'nextReviewAt': {
          'type': 'string',
          'description':
              'Optional ISO-8601 time for reconsideration, mainly for '
              'deferred or partiallySatisfied requests.',
        },
      },
      'required': ['requestId', 'status', 'reason'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.updateReport,
    description:
        '${TaskAgentReportPolicy.publicationRule} Provide a compact one-liner '
        'tagline, a short TLDR summary, and the full report as sections. '
        'Follow the report structure defined in your report '
        'directive. Write in the task content language. Express your '
        'personality and voice from your directives.',
    parameters: {
      'type': 'object',
      'properties': {
        'oneLiner': {
          'type': 'string',
          'description':
              'A concise task tagline for compact task-card subtitles. '
              'Keep it to a short single sentence or phrase that captures '
              'the current state, next step, or risk clearly.',
        },
        'tldr': {
          'type': 'string',
          'description':
              'A concise 1-3 sentence overview of the task '
              'state. This is shown in the collapsed view. Be punchy and '
              'include 1-2 relevant emojis.',
        },
        'sections': {
          'type': 'array',
          'description':
              'The full updated report, one entry per section in reading '
              'order. Each heading the report directive names becomes a '
              'section title.',
          'items': TaskAgentReportPolicy.sectionSchema,
        },
      },
      'required': ['oneLiner', 'tldr', 'sections'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.retractSuggestions,
    description:
        'Withdraw one or more of your own previously-proposed changes that '
        'are no longer relevant (the current task state already matches '
        'them, or they duplicate another open proposal). The user is NOT '
        'prompted — the retraction is recorded in your decision history '
        'and the items disappear from the active suggestion list. Use this '
        'to keep the user-facing list free of stale proposals. Only '
        'already-pending items can be retracted; items already confirmed, '
        'rejected, or retracted are no-ops.',
    parameters: {
      'type': 'object',
      'properties': {
        'proposals': {
          'type': 'array',
          'minItems': 1,
          'items': {
            'type': 'object',
            'properties': {
              'fingerprint': {
                'type': 'string',
                'description':
                    'The fingerprint shown in the proposal ledger for the '
                    'item you want to withdraw. Must exactly match an '
                    "`fp=...` value from the ledger's Open section.",
              },
              'reason': {
                'type': 'string',
                'minLength': 1,
                'maxLength': 500,
                'description':
                    'One short sentence explaining why this proposal is '
                    'no longer relevant (e.g. "priority is already P1", '
                    '"user added this item manually", "duplicate of '
                    'open proposal fp=a7c…").',
              },
            },
            'required': ['fingerprint', 'reason'],
            'additionalProperties': false,
          },
          'description':
              'One entry per proposal you want to retract in this call.',
        },
      },
      'required': ['proposals'],
      'additionalProperties': false,
    },
  ),
  AgentToolDefinition(
    name: TaskAgentToolNames.recordObservations,
    description:
        'Record private notes for later wakes: only what they need and '
        'cannot read from the task log, task state, proposal ledger or pull '
        'requests — the reason for a non-obvious decision, a preference or '
        'settled question, an anomaly, a tool failure. Never restate task '
        "state, never copy the user's words (cite the entry id) and never "
        'repeat an earlier observation: if it changed, record the change '
        'with [[supersedes:<observationId>]]. Recording nothing is normal, '
        "and never a reason to skip the task's other tool calls. "
        'For grievances and excellence notes, set priority to "critical". '
        'Give "notable" and "critical" observations a category.',
    parameters: recordObservationsParameters(
      textDescription:
          'One fact, at most $taskObservationMaxChars characters. For '
          'critical priority, three short sentences: what happened, why it '
          'matters, what should change.',
      maxItems: taskObservationMaxItems,
    ),
  ),
  const AgentToolDefinition(
    name: TaskAgentToolNames.flagUnmetRequest,
    description:
        'Tell the user, on the task card, that you could not do what they '
        'asked of you: your wake completes, but their request does not. Use '
        'it when a tool cannot express the request (it takes fewer items '
        'than were dictated, or lacks a field the user needs), a capability '
        'you would need is missing, a tool call kept failing, or the user '
        'is frustrated that what they meant did not happen. The card shows '
        'your reason until the user clears it, and points them at your '
        'observations. Do not use it for work that is merely waiting on '
        "someone, for a proposal awaiting the user's confirmation, or for a "
        'request you partly met and will finish next wake. Check the Unmet '
        'Request section first: do not flag the same request again while '
        'it stands.',
    parameters: {
      'type': 'object',
      'properties': {
        'reason': {
          'type': 'string',
          'description':
              "One short sentence to the user, in the task's language, "
              'naming what you could not do — e.g. "I could only log one '
              'of the five time blocks you dictated." No apology, no '
              'internals.',
        },
        'details': {
          'type': 'string',
          'description':
              'A private paragraph for the agent internals: what was '
              'asked, what you tried, which tool or capability fell short, '
              'and what would let you meet the request.',
        },
      },
      'required': ['reason', 'details'],
      'additionalProperties': false,
    },
  ),
];
