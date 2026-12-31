import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/query/query_chat_controller.dart';
import 'package:lotti/features/agents/query/query_chat_model.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/agents/query/query_transcription_provider.dart';
import 'package:lotti/features/agents/ui/chat/dictated_input.dart';
import 'package:lotti/features/agents/ui/query/query_chat_model_line.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_icon_action.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the bar's controls by.
abstract final class DocumentAskBarKeys {
  static const field = Key('document-ask-field');
  static const quote = Key('document-ask-quote');
  static const letGo = Key('document-ask-let-go');
  static const editLine = Key('document-ask-edit-line');
  static const running = Key('document-ask-running');
}

/// Asks for a change to a document from its own page: for all of it, or for the
/// line the user [picked], quoted above the field.
///
/// What is asked goes to the document's chat, so it is there to go back to. A
/// change is made at once and shows in the text; an answer that is a question
/// instead opens the chat it is in.
class DocumentAskBar extends ConsumerStatefulWidget {
  const new({
    required this.chatKey,
    required this.document,
    required this.title,
    required this.words,
    required this.picked,
    required this.onLetGo,
    required this.onEditLine,
    required this.onAsked,
    required this.onNotAsked,
    super.key,
  });

  final QueryChatKey chatKey;
  final TaskDocumentKey document;
  final String title;

  /// What is being written, kept by the page: the bar goes away and comes back.
  final TextEditingController words;
  final DocumentLine? picked;
  final VoidCallback onLetGo;
  final ValueChanged<DocumentLine> onEditLine;

  /// A request is on its way.
  final VoidCallback onAsked;

  /// Nothing came of a request: its words are the user's to send again. Called
  /// also when the bar has gone meanwhile.
  final ValueChanged<String> onNotAsked;

  @override
  ConsumerState<DocumentAskBar> createState() => _DocumentAskBarState();
}

class _DocumentAskBarState extends ConsumerState<DocumentAskBar> {
  /// The chat the request went to; null before the first one.
  String? _chatId;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.words.addListener(_changed);
  }

  @override
  void dispose() {
    widget.words.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _send() async {
    final words = widget.words.text;
    if (_sending || words.trim().isEmpty) return;
    final messages = context.messages;
    final container = ProviderScope.containerOf(context, listen: false);
    final provider = queryChatControllerProvider(widget.chatKey);
    final repository = ref.read(taskDocumentRepositoryProvider);
    final documentId = widget.document.documentId;
    final line = widget.picked?.words ?? '';
    final onNotAsked = widget.onNotAsked;
    setState(() {
      _sending = true;
      _error = null;
    });
    // What it stays at when nothing is sent, which is no failure.
    var status = QueryTurnStatus.cancelled;
    var isChanged = false;
    var isTaken = false;
    try {
      final before = (await repository.document(documentId))?.data.current?.id;
      final chat = container.read(provider.notifier);
      final id = await chat.aboutDocument(documentId, title: widget.title);
      if (id == null) return;
      // Something said in the chat is still being answered: one at a time.
      if (container.read(provider).local(id).status ==
          QueryTurnStatus.running) {
        if (mounted) container.read(_pane.notifier).open = true;
        return;
      }
      if (mounted) {
        setState(() => _chatId = id);
        // Not what was typed since.
        final now = widget.words.text;
        widget.words.text = now.startsWith(words)
            ? now.substring(words.length).trimLeft()
            : now;
        widget.onAsked();
        isTaken = true;
      }
      status = QueryTurnStatus.failed;
      await chat.send(
        id,
        text: line.isEmpty ? words.trim() : '“$line”\n${words.trim()}',
      );
      final turn = container.read(provider).local(id);
      status = turn.status;
      final document = await repository.document(documentId);
      final version = document == null
          ? null
          : await repository.currentVersion(document);
      // Another device, or another request, may have written one meanwhile.
      isChanged =
          version?.meta.id != before &&
          turn.requestQuestionId != null &&
          (version?.data.changeEffectKey?.startsWith(
                'query-chat:${turn.requestQuestionId}:',
              ) ??
              false);
    } on Object {
      status = QueryTurnStatus.failed;
      rethrow;
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
          if (status == QueryTurnStatus.failed ||
              status == QueryTurnStatus.unavailable) {
            _error = messages.documentAskFailed;
          }
        });
      }
      if (isTaken && status != QueryTurnStatus.idle) onNotAsked(words);
    }
    // It asked back, or could not say it in the text: that is in the chat.
    if (mounted && status == QueryTurnStatus.idle && !isChanged) {
      container.read(_pane.notifier).open = true;
    }
  }

  NotifierProvider<QueryPaneOpen, bool> get _pane =>
      queryPaneOpenProvider(widget.chatKey.scope);

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final picked = widget.picked;
    final chatId = _chatId;
    final model = ref
        .watch(queryChatProfileProvider(widget.chatKey))
        .value
        ?.effectiveChatModel
        ?.name;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (picked != null)
          Padding(
            key: DocumentAskBarKeys.quote,
            padding: EdgeInsets.only(bottom: tokens.spacing.step2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    picked.words,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.styles.others.caption.copyWith(
                      color: tokens.colors.text.mediumEmphasis,
                    ),
                  ),
                ),
                DesignSystemButton(
                  key: DocumentAskBarKeys.editLine,
                  label: messages.taskDocumentsEditAction,
                  variant: DesignSystemButtonVariant.quiet,
                  onPressed: () => widget.onEditLine(picked),
                ),
                DesignSystemIconAction(
                  key: DocumentAskBarKeys.letGo,
                  icon: LottiIcons.close,
                  tooltip: messages.documentAskClearLine,
                  onPressed: widget.onLetGo,
                ),
              ],
            ),
          ),
        DictatedInput(
          key: DocumentAskBarKeys.field,
          controller: widget.words,
          hintText: picked != null
              ? messages.documentAskLineHint
              : messages.documentAskHint,
          errorText: _error,
          helperText: _sending
              ? messages.documentChangeRunning(
                  model ?? messages.documentWriterUnnamed,
                )
              : null,
          dictation: () =>
              ref.read(queryDictationProvider(widget.chatKey.scope)),
          onSend: _sending || widget.words.text.trim().isEmpty ? null : _send,
          onStop: _sending && chatId != null
              ? () => ref
                    .read(queryChatControllerProvider(widget.chatKey).notifier)
                    .cancel(chatId)
              : null,
          leading: QueryChatModelLine(
            chatKey: widget.chatKey,
            title: messages.modelChoiceWriter,
          ),
        ),
      ],
    );
  }
}
