----------------------- MODULE ProposedDocumentRecovery -----------------------
(***************************************************************************)
(* A document the task agent proposes and the user generates (ADR 0187).   *)
(* Generate confirms the proposal; its dispatch makes one paid writing     *)
(* call, saves the text it returns as a draft on this device, and only     *)
(* then stores the draft as the document's first version, under a version *)
(* id derived from the effect and the draft. The app can die between any  *)
(* two of those steps. Another device can generate the same proposal      *)
(* while the two are apart, and its first draft can reach this device     *)
(* before this device's own is stored.                                     *)
(*                                                                         *)
(* What is modelled, and where it lives in the Dart code:                  *)
(*                                                                         *)
(*   Generate  the review card's Generate: ChangeSetConfirmationService.   *)
(*             confirmItem with the user's choices, the dispatch recorded  *)
(*             first (ChangeDispatchIntents)                               *)
(*   Call      the paid writing call: TaskDocumentGenerator.generate       *)
(*   Save      ProposedDocumentDrafts.save                                 *)
(*   Store     TaskDocumentSource.apply(firstDraft: true): the version     *)
(*             under its derived id, beside another device's first draft  *)
(*             when that one is there already                              *)
(*   Clear     ProposedDocumentDrafts.clear, then the outcome written     *)
(*   Unknown   a resumed dispatch with no saved draft and no document:    *)
(*             markOutcomeUnknown, and the item back to pending           *)
(*   Restart   ChangeSetConfirmationService.resumeInterrupted, which      *)
(*             marks the dispatch resumed                                  *)
(*   Peer      the other device's first draft arriving by sync            *)
(***************************************************************************)
EXTENDS Naturals, FiniteSets

CONSTANTS
    MaxAsks,          \* how often the user presses Generate
    MaxCrashes,
    MaxPeer,          \* first drafts arriving from another device
    ResumeAsksFirst,  \* a resumed dispatch with nothing saved asks the user
                      \* again; FALSE calls the model again on its own
    FirstDraftAside   \* a first draft arriving second joins the history
                      \* and leaves the shown version; FALSE writes it as
                      \* the next version over the other device's

Drafts == 1..(MaxAsks + MaxCrashes)
None == 0
Peer == 100  \* the other device's first draft

VARIABLES
    status,     \* the item: "pending" or "confirmed"
    pc,         \* the local dispatch: "idle", "call", "save", "store",
                \* "clear", "unknown" or "finish"
    resumed,    \* the dispatch in flight was resumed at a start
    held,       \* the text a paid call returned, not yet saved
    draft,      \* the saved draft's id, or None
    versions,   \* the versions the document holds
    head,       \* the version the document shows, or None
    intent,     \* a dispatch recorded and not yet finished
    up,
    crashes,
    peers,
    asks,       \* ghost: Generate presses
    calls,      \* ghost: paid writing calls
    saved,      \* ghost: every draft ever saved
    nextDraft

vars == <<status, pc, resumed, held, draft, versions, head, intent, up,
          crashes, peers, asks, calls, saved, nextDraft>>

Init ==
    /\ status = "pending"
    /\ pc = "idle"
    /\ resumed = FALSE
    /\ held = FALSE
    /\ draft = None
    /\ versions = {}
    /\ head = None
    /\ intent = FALSE
    /\ up = TRUE
    /\ crashes = 0
    /\ peers = 0
    /\ asks = 0
    /\ calls = 0
    /\ saved = {}
    /\ nextDraft = 1

\* Where a dispatch starts (applyProposedDocument): a saved draft is stored;
\* a document already there was written; a resumed dispatch with neither
\* asks before it pays again; otherwise the call.
Begin(isResumed) ==
    IF draft # None THEN "store"
    ELSE IF versions # {} THEN "finish"
    ELSE IF isResumed /\ ResumeAsksFirst THEN "unknown"
    ELSE "call"

Generate ==
    /\ up
    /\ pc = "idle"
    /\ status = "pending"
    /\ asks < MaxAsks
    /\ status' = "confirmed"
    /\ intent' = TRUE
    /\ asks' = asks + 1
    /\ resumed' = FALSE
    /\ pc' = Begin(FALSE)
    /\ UNCHANGED <<held, draft, versions, head, up, crashes, peers, calls,
                   saved, nextDraft>>

Call ==
    /\ up
    /\ pc = "call"
    /\ calls' = calls + 1
    /\ held' = TRUE
    /\ pc' = "save"
    /\ UNCHANGED <<status, resumed, draft, versions, head, intent, up,
                   crashes, peers, asks, saved, nextDraft>>

Save ==
    /\ up
    /\ pc = "save"
    /\ nextDraft \in Drafts
    /\ draft' = nextDraft
    /\ saved' = saved \cup {nextDraft}
    /\ nextDraft' = nextDraft + 1
    /\ held' = FALSE
    /\ pc' = "store"
    /\ UNCHANGED <<status, resumed, versions, head, intent, up, crashes,
                   peers, asks, calls>>

\* Idempotent by the derived version id: storing a draft twice holds it once.
Store ==
    /\ up
    /\ pc = "store"
    /\ versions' = versions \cup {draft}
    /\ head' = IF head = None \/ ~FirstDraftAside THEN draft ELSE head
    /\ pc' = "clear"
    /\ UNCHANGED <<status, resumed, held, draft, intent, up, crashes, peers,
                   asks, calls, saved, nextDraft>>

Clear ==
    /\ up
    /\ pc = "clear"
    /\ draft' = None
    /\ pc' = "finish"
    /\ UNCHANGED <<status, resumed, held, versions, head, intent, up,
                   crashes, peers, asks, calls, saved, nextDraft>>

Finish ==
    /\ up
    /\ pc = "finish"
    /\ pc' = "idle"
    /\ intent' = FALSE
    /\ UNCHANGED <<status, resumed, held, draft, versions, head, up,
                   crashes, peers, asks, calls, saved, nextDraft>>

\* A retryable failure: the item reads pending again, with the warning that
\* generating again may cost again.
Unknown ==
    /\ up
    /\ pc = "unknown"
    /\ status' = "pending"
    /\ pc' = "idle"
    /\ intent' = FALSE
    /\ UNCHANGED <<resumed, held, draft, versions, head, up, crashes, peers,
                   asks, calls, saved, nextDraft>>

Crash ==
    /\ up
    /\ crashes < MaxCrashes
    /\ pc # "idle"
    /\ up' = FALSE
    /\ pc' = "idle"
    /\ held' = FALSE
    /\ crashes' = crashes + 1
    /\ UNCHANGED <<status, resumed, draft, versions, head, intent, peers,
                   asks, calls, saved, nextDraft>>

Restart ==
    /\ ~up
    /\ up' = TRUE
    /\ IF intent /\ status = "confirmed"
       THEN /\ pc' = Begin(TRUE)
            /\ resumed' = TRUE
            /\ UNCHANGED intent
       ELSE /\ pc' = "idle"
            /\ intent' = FALSE
            /\ UNCHANGED resumed
    /\ UNCHANGED <<status, held, draft, versions, head, crashes, peers, asks,
                   calls, saved, nextDraft>>

\* The other device's first draft of the same document arrives: the
\* document shows whichever first draft it held first.
PeerDraft ==
    /\ peers < MaxPeer
    /\ peers' = peers + 1
    /\ versions' = versions \cup {Peer}
    /\ head' = IF head = None THEN Peer ELSE head
    /\ UNCHANGED <<status, pc, resumed, held, draft, intent, up, crashes,
                   asks, calls, saved, nextDraft>>

Next ==
    \/ Generate \/ Call \/ Save \/ Store \/ Clear \/ Finish \/ Unknown
    \/ Crash \/ Restart \/ PeerDraft

Spec == Init /\ [][Next]_vars

-----------------------------------------------------------------------------
TypeOK ==
    /\ status \in {"pending", "confirmed"}
    /\ pc \in {"idle", "call", "save", "store", "clear", "unknown", "finish"}
    /\ draft \in Drafts \cup {None}
    /\ versions \subseteq Drafts \cup {Peer}
    /\ head \in Drafts \cup {Peer, None}
    /\ calls \in Nat
    /\ asks \in 0..MaxAsks

Quiet == up /\ pc = "idle" /\ ~intent

\* Every paid call answers a Generate the user pressed: a restart never pays.
NoUnaskedPayment == calls <= asks

\* A text that was paid for and saved is never lost: it is in the document's
\* history or still saved to be stored.
PaidDraftKept == \A d \in saved : d \in versions \/ d = draft

\* Once nothing is in flight, an item shown generated has a document.
GeneratedMeansWritten ==
    (Quiet /\ status = "confirmed") => head # None

\* What the document shows never changes under it: a first draft arriving
\* second joins the history beside the one shown.
HeadStable == [][head # None => head' = head]_vars
=============================================================================
