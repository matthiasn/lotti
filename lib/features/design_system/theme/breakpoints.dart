import 'package:flutter/widgets.dart';

/// The minimum window width at which the app switches from mobile layout
/// (bottom navigation bar) to desktop layout (persistent left sidebar).
const kDesktopBreakpoint = 960.0;

/// Returns `true` when the current window is wide enough for the desktop
/// layout (sidebar + content area instead of bottom navigation).
bool isDesktopLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= kDesktopBreakpoint;

/// The shared reading measure for detail-page content (tasks, logbook
/// entries): body columns cap at this width on wide windows so lines stay
/// readable instead of running the full pane. Non-binding below this width.
///
/// 960 (widened from 760): at 760, the AI summary card's footer (wake
/// status/countdown chip beside the "Automatische Aktualisierungen" label +
/// switch) didn't have room to stay on one line in German, wrapping into an
/// unbalanced two-row layout.
const kDetailContentMaxWidth = 960.0;

/// The content measure of the Events pages — the list and an event's own
/// page — and of a person's page. Wider than [kDetailContentMaxWidth] because
/// each sets more than one column: the event page a 320 px tasks rail beside
/// its text, the list a wall of cards, a person their timeline beside them.
const kEventsContentMaxWidth = 1080.0;

/// The pane width from which the Events pages take their wide form: the
/// event's cover becomes a framed picture under the bar, and the list's *New
/// event* button moves beside the page title.
const kEventsWideMinWidth = 900.0;

/// The tallest a task's cover art may stand above its title. The cover is a
/// 16:9 picture of the column's width, which on a phone is ~220 but at the
/// full [kDetailContentMaxWidth] reaches 540 — 60% of a laptop window, so the
/// title, metadata and agent summary all started at or below the fold. Above
/// this height the cover becomes a banner cropped from its top.
const kTaskCoverMaxHeight = 320.0;

/// The reading measure for running prose inside a wide column — a timeline
/// row's words, a note: about 70 characters of body text, where the eye
/// still finds the start of the next line — 600 sets bodyMedium at about
/// 70 characters. [kDetailContentMaxWidth] caps a
/// page; this caps a paragraph on it, so a desktop pane no longer sets a
/// check-in's note in 100-character lines (design panel 2026-10-15, product
/// owner approved).
const kProseMeasureWidth = 600.0;

/// The reading measure for a detail column made of *worded action rows* rather
/// than prose — a short list where each row is a few words with a leading glyph
/// and a trailing affordance.
///
/// Deliberately narrower than [kDetailContentMaxWidth]. That measure is sized
/// for body copy; stretched across it, a three-word row puts its trailing
/// glyph most of a window from its label and the list stops reading as a list
/// at all — three horizontal rules instead. Non-binding on a phone, where the
/// column is already narrower than this.
///
/// Used by the task first-run band, which also lends it to the whole content
/// column while it renders so the title field, the chip lane and the band
/// share one right edge.
const kActionListContentMaxWidth = 520.0;

/// The unified Goals surfaces' content measure — the goals list and the goal
/// detail dashboard. Deliberately narrower than what the Habits dashboard
/// effectively renders (~900 beside the desktop sidebar): design review of
/// the goal cards found the 900 measure too wide for their content — the
/// corner reading blocks and day tracks read better on a tighter card.
/// (Originally 700 per the "Goals, Unified" handover, then 900 for Habits
/// parity; 760 is the reviewed middle.) Non-binding below this width — both
/// surfaces keep their own gutters on small screens, so content never
/// touches the edges.
const kUnifiedGoalsContentMaxWidth = 760.0;

/// The width at which a page header folds its tools (filter tabs, search)
/// from one row beside the title into a second line beneath it — the
/// habits-header breakpoint, shared by the unified Goals header.
const kPageHeaderFoldWidth = 520.0;

/// The narrowest each column of a side-by-side document review may be (ADR
/// 0167, direction B). Two of them with their gap fit inside
/// [kDetailContentMaxWidth], so a review shows the current and the proposed
/// version side by side wherever the detail pane is at its full measure, and
/// one column — the changes in reading order — wherever it is not. Below
/// [kProseMeasureWidth] by design: a column is half a comparison, not a page.
const kReviewColumnMinWidth = 440.0;

/// The narrowest a task's document may be beside its task in the desktop
/// detail pane. Below [kProseMeasureWidth] by design: at this width a line
/// still holds about as many words as on a phone, and the task beside it
/// keeps [kActionListContentMaxWidth].
const kDocumentPaneMinWidth = 440.0;

/// The width of an agent conversation: a goal's or a person's side sheet
/// (design handover §4b: "~400px right overlay"), which slides in over the
/// page, and the narrowest a task, project or category chat docks at as a
/// column beside its detail (`QueryCompanion.minimumChatWidth`).
const kAgentChatSheetWidth = 400.0;

/// The narrowest window that hosts the docked day-view column (and its
/// collapsed rail). Below this, sidebar + content + column would starve the
/// content pane — a 960-wide "desktop" window minus a 256 sidebar and a
/// 300-minimum column leaves the active page ~400px, phone-narrow — so the
/// column only exists on windows with room for all three.
const kDayViewPanelMinWindowWidth = 1200.0;

/// The narrowest row width that can host an inline trailing control (a
/// stepper, say) beside the row's title without starving the title's measure.
/// Below this, the control drops to the row's secondary line.
///
/// 496 is the measured point at which a two-word title, a cadence stepper
/// and a trailing checkbox stop fitting on one 16dp-padded row.
const kRowInlineControlMinWidth = 496.0;

/// The fixed width for a short numeric target input rendered inline beside a
/// row title (a unit-labelled amount, a step count). Wide enough for a
/// five-digit value plus its unit label, narrow enough to leave the row's
/// title its measure.
const kInlineTargetInputWidth = 320.0;

/// The narrowest a sticky action bar's recording row may be and still share
/// the actions' line: its fixed parts (dot, time, pause, Stop and their
/// gaps, about 190) plus about 90 of level, so the line still reads. Below it the
/// row wraps under the actions.
const kActionBarRecordingRowMinWidth = 280.0;

/// The widest a sticky action bar's recording row grows, beside the actions
/// or under them: a phone's width of it, centred, rather than a level line
/// stretched across a desktop bar.
const kActionBarRecordingRowMaxWidth = 360.0;

/// The habit editor's desktop side panel: two phone-width columns
/// (`kActionListContentMaxWidth` each, less the gutter between them) so the
/// whole form is on screen without scrolling. Like [kAgentChatSheetWidth], a
/// reviewed layout width rather than a token — a panel is not a component.
const kHabitEditorPanelWidth = 800.0;

/// The narrowest pane that shows the map of a day beside its entries instead of over
/// them: a list a phone wide, and a map as wide as two thirds of it.
const kDayMapBesideMinWidth = 640.0;
