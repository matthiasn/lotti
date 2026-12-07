import 'package:lotti/features/agents/memory/memory_search.dart';
import 'package:lotti/features/agents/tools/agent_tool_registry.dart';
import 'package:lotti/features/agents/workflow/agent_observations.dart';
import 'package:lotti/features/daily_os_next/agents/tools/day_agent_tool_names.dart';

/// Foundation-phase tools exposed to the Daily OS day agent.
final dayAgentTools = <AgentToolDefinition>[
  const AgentToolDefinition(
    name: DayAgentToolNames.replyToUser,
    description:
        "Answer the user in the day's planning chat. Call exactly once when "
        'FACTS carry a <day_chat> section, after any plan tool calls, in the '
        "user's language. Say what you changed or proposed, and end with "
        'the one question that moves the plan on, if any.',
    parameters: {
      'type': 'object',
      'additionalProperties': false,
      'properties': {
        'message': {
          'type': 'string',
          'description': 'The complete, concise reply shown to the user.',
        },
        'quick_replies': {
          'type': 'array',
          'maxItems': dayChatQuickRepliesMax,
          'items': {'type': 'string'},
          'description':
              'When the message ends in a question with a few likely '
              "answers: up to three of them, each a short reply in the user's "
              'language and voice, as they would type it. Leave out otherwise.',
        },
      },
      'required': ['message'],
    },
  ),
  AgentToolDefinition(
    name: DayAgentToolNames.recordObservations,
    description:
        'Record private observations for future Daily OS wakes and template '
        'evolution. Use this for timing preferences, uncertainty, capacity '
        'patterns, and wake outcome notes.',
    parameters: recordObservationsParameters(
      textDescription: 'Observation content.',
    ),
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.setNextWake,
    description:
        'Schedule the next useful Daily OS wake. Use ISO-8601 local date-time '
        'for at and include a concise reason. Do not schedule noisy or '
        'repetitive wakes.',
    parameters: {
      'type': 'object',
      'properties': {
        'at': {
          'type': 'string',
          'description': 'ISO-8601 local date-time for the next wake.',
        },
        'reason': {
          'type': 'string',
          'description': 'Why this wake will be useful to the user.',
        },
      },
      'required': ['at', 'reason'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.searchMemory,
    description:
        'Recall specific past detail from your memory. With `query`, searches '
        'the full capture-and-observation log across every day — including '
        'detail folded out of the current summary — for entries containing all '
        'the given keywords. With `from`/`to`, only entries in that period, '
        'with or without keywords. With `ids`, pulls up specific entries by id, e.g. '
        'to follow a [[relation:id]] link surfaced in a prior result. Provide '
        '`query`, a period, or `ids`.',
    parameters: memorySearchParameters,
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.submitCapture,
    description:
        'Persist a user capture transcript and enqueue parsing. capturedAt '
        'must be an ISO-8601 date-time.',
    parameters: {
      'type': 'object',
      'properties': {
        'transcript': {
          'type': 'string',
          'description': 'Pre-transcribed capture text.',
        },
        'capturedAt': {
          'type': 'string',
          'description': 'ISO-8601 date-time when the user captured it.',
        },
        'audioRef': {
          'type': 'string',
          'description': 'Optional JournalAudio id once STT is wired.',
        },
      },
      'required': ['transcript', 'capturedAt'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.parseCaptureToItems,
    description:
        'Persist parsed items for the capture currently being reconciled. '
        'Use confidenceScore >= 0.75 for strong matches, 0.5-0.75 for '
        'low-confidence matches, and <0.5 for new items.',
    parameters: {
      'type': 'object',
      'properties': {
        'captureId': {'type': 'string'},
        'items': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              'kind': {
                'type': 'string',
                'enum': ['newTask', 'matched', 'update'],
              },
              'title': {'type': 'string'},
              'categoryId': {'type': 'string'},
              'confidenceScore': {
                'type': 'number',
                'minimum': 0,
                'maximum': 1,
              },
              'spokenPhrase': {'type': 'string'},
              'matchedTaskId': {'type': 'string'},
              'estimateMinutes': {'type': 'integer'},
              'timeAnchor': {'type': 'string'},
              'proposedUpdate': {'type': 'string'},
            },
            'required': ['kind', 'title', 'categoryId', 'confidenceScore'],
            'additionalProperties': false,
          },
        },
      },
      'required': ['captureId', 'items'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.matchToCorpus,
    description:
        'Find existing task candidates for a capture phrase. Use for cheap '
        'did-you-mean follow-ups, not for the initial parse.',
    parameters: {
      'type': 'object',
      'properties': {
        'phrase': {'type': 'string'},
        'categoryHint': {'type': 'string'},
      },
      'required': ['phrase'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.linkCapturePhraseToTask,
    description: 'Attach a parsed capture item to an existing task.',
    parameters: {
      'type': 'object',
      'properties': {
        'captureItemId': {'type': 'string'},
        'taskId': {'type': 'string'},
      },
      'required': ['captureItemId', 'taskId'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.breakCaptureLink,
    description: 'Remove a parsed capture item task link.',
    parameters: {
      'type': 'object',
      'properties': {
        'captureItemId': {'type': 'string'},
      },
      'required': ['captureItemId'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.surfacePendingDecisions,
    description:
        'List overdue, in-progress, missed-recurring, and due-today task '
        'decisions for a Daily OS day.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description':
              'The day id for this wake, copied from `<day>.dayId` — for '
              'example dayplan-2026-09-17. It is never blank and never '
              'another day: a call naming a different day is rejected.',
        },
      },
      'required': ['dayId'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.applyTriage,
    description:
        'Apply a reconcile triage action. Actions: today, doNow, defer, '
        'done, drop. defer requires deferTo.',
    parameters: {
      'type': 'object',
      'properties': {
        'taskId': {'type': 'string'},
        'action': {
          'type': 'string',
          'enum': ['today', 'doNow', 'defer', 'done', 'drop'],
        },
        'deferTo': {
          'type': 'string',
          'description': 'ISO-8601 date-time for deferred tasks.',
        },
      },
      'required': ['taskId', 'action'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.createTaskFromPhrase,
    description:
        'Create a real task from a capture phrase and return the new taskId. '
        'When captureItemId is supplied, the parsed item is linked to it.',
    parameters: {
      'type': 'object',
      'properties': {
        'phrase': {'type': 'string'},
        'category': {'type': 'string'},
        'estimate': {'type': 'integer'},
        'dueAnchor': {'type': 'string'},
        'captureItemId': {'type': 'string'},
      },
      'required': ['phrase', 'category'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.proposeTask,
    description:
        'Propose a new task for work the user named that no task covers. '
        'Nothing is created: the proposal shows under your reply, where the '
        'user can change its category and then create or skip it. Returns '
        'the proposalId.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description':
              'The day id for this wake, copied from `<day>.dayId` — never '
              'blank and never another day.',
        },
        'title': {
          'type': 'string',
          'description':
              'The task as the user would name it — also the title of the '
              'block you place for it.',
        },
        'category': {
          'type': 'string',
          'description': 'The id of one of `categories`.',
        },
        'estimate': {
          'type': 'integer',
          'description': 'Estimated minutes, when known.',
        },
        'dueAnchor': {
          'type': 'string',
          'description': '"today", "tomorrow" or an ISO-8601 date-time.',
        },
        'reason': {
          'type': 'string',
          'description': 'One short line on why, shown on the proposal.',
        },
      },
      'required': ['dayId', 'title', 'category'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.draftDayPlan,
    description:
        'Persist a drafted day plan. The model supplies blocks and optional '
        'energy bands. Every ai block must include a non-empty reason.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description':
              'The day id for this wake, copied from `<day>.dayId` — for '
              'example dayplan-2026-09-17. It is never blank and never '
              'another day: a call naming a different day is rejected.',
        },
        'dayDate': {
          'type': 'string',
          'description': 'ISO-8601 date-time for the local day being drafted.',
        },
        'captureId': {'type': 'string'},
        'decidedTaskIds': {
          'type': 'array',
          'items': {'type': 'string'},
        },
        'dayLabel': {'type': 'string'},
        'askedFor': {
          'type': 'string',
          'enum': ['named', 'dayPlanned'],
          'description':
              'In a day chat, required: "named" when the user named the work '
              'to plan, "dayPlanned" when they asked you to plan the day '
              'without naming it. Leave it out elsewhere.',
        },
        'blocks': {
          'type': 'array',
          'description':
              'The complete resulting plan. While the day has availableMinutes '
              'left it must not be empty: if nothing can be placed, send one '
              'buffer block whose note says why. When planning_window is '
              'closed (the day is over), '
              'use [] for an empty baseline or repeat every baseline block '
              'unchanged; never add or remove a block.',
          'items': {
            'type': 'object',
            'properties': {
              'id': {'type': 'string'},
              'title': {'type': 'string'},
              'taskId': {
                'type': 'string',
                'description':
                    'REQUIRED whenever the block does the work of a task you '
                    'were shown — whether it came from drafting.decidedTasks '
                    'or from the task corpus. It is what links the block to '
                    'that task, so a block without it tracks no time and '
                    'moves no status. Omit it only for buffer / calendar '
                    'blocks that have no backing task.',
              },
              'userWords': {
                'type': 'string',
                'description':
                    "In a day chat: the user's own words that asked for this "
                    "block's task, quoted from their messages. Leave it out "
                    'when they asked you to plan the day without naming work.',
              },
              'userTime': {
                'type': 'string',
                'description':
                    'In a day chat: the time the user gave this block, as '
                    '"HH:mm" — "the call is at 13:00" gives 13:00. The block '
                    'must start then. Leave it out when they gave none; a '
                    'deadline ("before 15:00") is not a start.',
              },
              'categoryId': {'type': 'string'},
              'start': {
                'type': 'string',
                'description': 'ISO-8601 block start time.',
              },
              'end': {
                'type': 'string',
                'description': 'ISO-8601 block end time.',
              },
              'type': {
                'type': 'string',
                // No `cal`: it means "imported calendar event" and this agent
                // is shown none, so the parser rejects one. Offering an option
                // whose every use fails only invites wasted turns.
                'enum': ['ai', 'buffer', 'manual'],
              },
              'state': {
                'type': 'string',
                // `committed` stays in the enum, unlike `cal`, because it has
                // one legitimate use: repeating a block the plan already had
                // as committed. Removing it would force a re-draft to call
                // such a block `drafted` and silently un-commit work the user
                // approved. The description carries the rule the parser
                // enforces, so the one valid case is reachable and the
                // invented one is not attempted.
                'enum': [
                  'drafted',
                  'committed',
                  'inProgress',
                  'completed',
                  'dropped',
                ],
                'description':
                    'Defaults to "drafted". Use "committed" ONLY to repeat a '
                    'block that is already committed in '
                    '`drafting.baselinePlan`, at the same id and start — it '
                    'asserts the user approved this block, and creating one '
                    'is rejected.',
              },
              'reason': {
                'type': 'string',
                'minLength': 1,
                'description':
                    'Why this block belongs here. Every block carries one, '
                    'and for an "ai" block it must be non-empty — the tool '
                    'handler rejects the whole draft otherwise. For a buffer '
                    'or calendar block a short phrase is enough.',
              },
              'note': {'type': 'string'},
              'remainingMinutes': {
                'type': 'integer',
                'minimum': 0,
                'description':
                    'When this block covers less of its task than that '
                    'task\u2019s estimateMinutes, the minutes left '
                    'unscheduled: '
                    'estimateMinutes minus the minutes this plan gives the '
                    'task. Set it instead of only describing the split in '
                    'the reason, so the day can show what is left. Omit it '
                    'when the block covers the whole task.',
              },
            },
            // `reason` is required because the writer rejects an ai block
            // without one, and a schema that stayed silent cost real drafts:
            // models omitted it and lost the whole plan to the rejection. The
            // closed-window echo of a legacy null-reason block stays valid —
            // the writer drops a reason the baseline lacks before comparing,
            // and that path persists the stored payload rather than the echo.
            'required': [
              'title',
              'categoryId',
              'start',
              'end',
              'type',
              'reason',
            ],
            'additionalProperties': false,
          },
        },
        'energyBands': {
          'type': 'array',
          'items': {
            'type': 'object',
            'properties': {
              'start': {
                'type': 'string',
                'description':
                    'ISO-8601 band start time on the plan day, like the '
                    'block times — not a bare "09:00".',
              },
              'end': {
                'type': 'string',
                'description':
                    'ISO-8601 band end time on the plan day, like the block '
                    'times — not a bare "17:00".',
              },
              'level': {
                'type': 'string',
                'enum': ['high', 'low', 'secondWind'],
              },
              'label': {'type': 'string'},
            },
            'required': ['start', 'end', 'level', 'label'],
            'additionalProperties': false,
          },
        },
      },
      'required': ['dayId', 'blocks'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.summarizeRecentPatterns,
    description:
        'Return transient learning-card payloads from recent day-agent '
        'drafts. Use before or during day-plan drafting.',
    parameters: {
      'type': 'object',
      'properties': {
        'asOf': {
          'type': 'string',
          'description': 'ISO-8601 date-time anchoring the lookback window.',
        },
        'lookbackDays': {'type': 'integer'},
      },
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.proposePlanDiff,
    description:
        'Propose a structured diff against an existing day plan. Emits a '
        'ChangeSet of moved/added/dropped block changes for the user to '
        'accept or revert. Every change must include a non-empty reason.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description':
              'The day id for this wake, copied from `<day>.dayId` — for '
              'example dayplan-2026-09-17. It is never blank and never '
              'another day: a call naming a different day is rejected.',
        },
        'baselinePlanId': {
          'type': 'string',
          'description':
              'ID of the DayPlanEntity this diff was computed against. '
              'Optional — when supplied, the handler rejects the diff if '
              'the live plan id has shifted (stale-baseline guard).',
        },
        'captureId': {
          'type': 'string',
          'description':
              'ID of the refinement-transcript CaptureEntity, if persisted.',
        },
        'changes': {
          'type': 'array',
          'minItems': 1,
          'items': {
            'type': 'object',
            'properties': {
              'action': {
                'type': 'string',
                'enum': ['moved', 'added', 'dropped'],
              },
              'blockId': {
                'type': 'string',
                'description':
                    'Required for moved/dropped; absent for added '
                    '(server assigns the new id).',
              },
              'from': {
                'type': 'object',
                'description':
                    'Original block snapshot. Required for moved/dropped.',
                'properties': {
                  'start': {'type': 'string'},
                  'end': {'type': 'string'},
                  'title': {'type': 'string'},
                  'categoryId': {'type': 'string'},
                },
                'additionalProperties': false,
              },
              'to': {
                'type': 'object',
                'description': 'Desired block shape. Required for moved/added.',
                'properties': {
                  'start': {'type': 'string'},
                  'end': {'type': 'string'},
                  'title': {'type': 'string'},
                  'categoryId': {'type': 'string'},
                  'taskId': {'type': 'string'},
                  'type': {
                    'type': 'string',
                    // See the draft_day_plan schema above: `cal` is not on
                    // offer while no calendar reaches this agent.
                    'enum': ['ai', 'buffer', 'manual'],
                  },
                  'reason': {'type': 'string', 'minLength': 1},
                  'remainingMinutes': {
                    'type': 'integer',
                    'minimum': 0,
                    'description':
                        'Minutes of this block\u2019s task left unscheduled '
                        'after the change. Send it whenever the change makes '
                        'the block cover more or less of its task, so the '
                        'remainder does not describe the block it used to be.',
                  },
                },
                'additionalProperties': false,
              },
              'reason': {
                'type': 'string',
                'minLength': 1,
                'description':
                    'Why this change. Required for every change. '
                    'For action="moved" or "dropped", you MUST also '
                    'include `blockId` and `from`. For action="moved" or '
                    '"added", you MUST also include `to`. The tool '
                    'handler rejects changes that violate these rules.',
              },
            },
            'required': ['action', 'reason'],
            'additionalProperties': false,
          },
        },
      },
      'required': ['dayId', 'changes'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.proposeKnowledge,
    description:
        'Durably remember something about how the user wants to be planned '
        '("memorize what I tell you"). Use a stable, reusable key (e.g. '
        '"deep-work-earliest-start"), a one-line hook for the always-on index, '
        'and the full verbatim statement. Set source to "userStated" only when '
        'the user told you directly; otherwise use "agentInferred". Either way '
        "the entry awaits the user's confirmation in their knowledge panel "
        'before it becomes durable. Re-using an existing key supersedes the '
        'prior value (recency wins).',
    parameters: {
      'type': 'object',
      'properties': {
        'key': {
          'type': 'string',
          'description': 'Stable slug grouping this knowledge across updates.',
        },
        'hook': {
          'type': 'string',
          'description': 'One-line summary for the always-on knowledge index.',
        },
        'statement': {
          'type': 'string',
          'description': 'The full, verbatim thing to remember.',
        },
        'value': {
          'type': 'string',
          'description': 'Optional structured value, e.g. "10:00 local".',
        },
        'scope': {
          'type': 'string',
          'description':
              '"global" (default), "category:<id>", or "project:<id>".',
        },
        'source': {
          'type': 'string',
          'enum': ['userStated', 'agentInferred'],
        },
        'tags': {
          'type': 'array',
          'items': {'type': 'string'},
          'description':
              'Optional short topic tags for this entry (e.g. "mornings", '
              '"deep-work"). Shown to the user as chips; reuse the same tag '
              'across related entries so they group.',
        },
      },
      'required': ['key', 'hook', 'statement'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.issueDayDirective,
    description:
        'Issue (or revise) your directive for one day: the distilled ledger '
        "the day's agent plans against. Include only bounded facts — "
        'commitments it must place/trade/escalate, the capacity budget, '
        'carry-over, hard constraints, and cross-day attention notes. Never '
        "transcripts or another day's log content. Re-issuing replaces the "
        'previous revision for that day. Coordinator-only.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description': 'The target day (dayplan-YYYY-MM-DD).',
        },
        'commitments': {
          'type': 'array',
          'maxItems': 12,
          'items': {
            'type': 'object',
            'properties': {
              'id': {
                'type': 'string',
                'description':
                    'Stable id of the underlying source record (award id, '
                    'agreement id, task id) so revisions keep referring to '
                    'the same commitment.',
              },
              'source': {
                'type': 'string',
                'enum': [
                  'attentionAward',
                  'standingAgreement',
                  'userCommitment',
                  'carryOver',
                ],
              },
              'title': {'type': 'string'},
              'windowStart': {
                'type': 'string',
                'description':
                    'Optional ISO-8601 window start; set with windowEnd, '
                    'within the target day.',
              },
              'windowEnd': {'type': 'string'},
              'minutes': {
                'type': 'integer',
                'description': 'Estimated minutes (1-1440), when known.',
              },
              'evidenceRefs': {
                'type': 'array',
                'items': {'type': 'string'},
              },
            },
            'required': ['id', 'source', 'title'],
            'additionalProperties': false,
          },
        },
        'capacityBudget': {
          'type': 'object',
          'properties': {
            'availableMinutes': {
              'type': 'integer',
              'minimum': 0,
              'maximum': 1440,
              'description':
                  'Total plannable minutes for the day before subtracting '
                  'alreadyScheduledMinutes. Use 0 when the day has no time '
                  'left.',
            },
            'alreadyScheduledMinutes': {'type': 'integer'},
            'energyBands': {
              'type': 'array',
              'items': {
                'type': 'object',
                'properties': {
                  'start': {'type': 'string'},
                  'end': {'type': 'string'},
                  'level': {
                    'type': 'string',
                    'enum': ['high', 'low', 'secondWind'],
                  },
                  'label': {'type': 'string'},
                },
                'required': ['start', 'end', 'level', 'label'],
                'additionalProperties': false,
              },
            },
          },
          'required': ['availableMinutes'],
          'additionalProperties': false,
        },
        'carryOver': {
          'type': 'array',
          'maxItems': 12,
          'items': {
            'type': 'object',
            'properties': {
              'title': {'type': 'string'},
              'reason': {'type': 'string', 'maxLength': 280},
              'taskId': {'type': 'string'},
              'itemId': {'type': 'string'},
            },
            'required': ['title', 'reason'],
            'additionalProperties': false,
          },
        },
        'constraints': {
          'type': 'array',
          'maxItems': 8,
          'items': {'type': 'string', 'maxLength': 280},
          'description': 'Hard bounds, e.g. protected windows.',
        },
        'attentionNotes': {
          'type': 'array',
          'maxItems': 8,
          'items': {'type': 'string', 'maxLength': 280},
          'description':
              'Distilled cross-day context relevant to this day, e.g. '
              '"third heavy commitment this week".',
        },
      },
      'required': ['dayId'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.raiseDayStatus,
    description:
        "Raise a typed status event for this wake's day — the upward channel "
        'the coordinator reads at its next digest. Raise `attentionNeeded` '
        'only for the typed reasons (never for routine progress); raise '
        '`onTrack` only when explicitly asked — silence already means fine. '
        '`dayClosed` marks the day done. At most one event per wake.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description':
              "This wake's day (dayplan-YYYY-MM-DD) — you cannot raise "
              "status for another agent's day.",
        },
        'status': {
          'type': 'string',
          'enum': ['onTrack', 'attentionNeeded', 'dayClosed'],
        },
        'reasons': {
          'type': 'array',
          'items': {
            'type': 'string',
            'enum': [
              'overCommitted',
              'directiveUnsatisfiable',
              'userDivergence',
              'processingBlocked',
            ],
          },
          'description':
              'Required (non-empty) for attentionNeeded; omit otherwise.',
        },
        'note': {
          'type': 'string',
          'maxLength': 500,
          'description':
              'Short context for the coordinator (max 500 characters).',
        },
      },
      'required': ['dayId', 'status'],
      'additionalProperties': false,
    },
  ),
  const AgentToolDefinition(
    name: DayAgentToolNames.writeDaySummary,
    description:
        'Write your contemporaneous summary of a day, in your own words, for '
        'your own future planning: one paragraph (max 500 characters) on what '
        'happened and WHY — the context the numbers cannot carry. Do not '
        'restate the planned-vs-recorded numbers; the facts line already '
        'shows them. Only today and yesterday are writable; writing again '
        'within that window replaces your earlier note for that day.',
    parameters: {
      'type': 'object',
      'properties': {
        'dayId': {
          'type': 'string',
          'description':
              'The day being summarized (dayplan-YYYY-MM-DD). Must be today '
              'or yesterday by the wall clock.',
        },
        'text': {
          'type': 'string',
          // Raw-input bound for schema-enforcing providers. The service's
          // post-normalization check stays authoritative: whitespace
          // collapse only shrinks text, so this is strictly narrower —
          // no input the service would accept is schema-rejected except
          // multi-line text whose collapsed form would have fit.
          'maxLength': 500,
          'description':
              'The summary paragraph (max 500 characters, single paragraph).',
        },
      },
      'required': ['dayId', 'text'],
      'additionalProperties': false,
    },
  ),
];
