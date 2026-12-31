import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/design_system/theme/typography_helpers.dart';
import 'package:lotti/features/documents/logic/document_lines.dart';
import 'package:lotti/features/documents/repository/opened_document.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/document_editing.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_editing_controller.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_text_field.dart';
import 'package:lotti/features/documents/ui/widgets/task_document_byline.dart';
import 'package:lotti/features/tts/engine/speech_text.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/utils/short_title.dart';
import 'package:lotti/widgets/markdown/markdown_title.dart';
import 'package:lotti/widgets/modal/confirmation_modal.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the editor's controls by.
abstract final class DocumentEditViewKeys {
  static const title = Key('document-edit-title');
  static const text = Key('document-edit-text');
  static const cancel = Key('document-edit-cancel');
  static const done = Key('document-edit-done');
}

/// The document's page with the cursor in it: title and text where they were
/// read, one page that scrolls, and a row for what cannot be typed.
///
/// Done writes one version ([OpenedDocument]). Cancel leaves the document as it
/// was, asking first when there is something to lose. Going somewhere else
/// without either keeps what was typed, as a version one can go back from.
///
/// One that was only made to be written by hand (`DocumentEditing.isNew`) takes
/// its title from its first line when it was given none, and is gone again when
/// nothing was typed.
class DocumentEditView extends ConsumerStatefulWidget {
  const new({
    required this.document,
    required this.editing,
    required this.onLeft,
    super.key,
  });

  final TaskDocumentEntry document;
  final DocumentEditing editing;

  /// The document was taken away again, as nothing was typed in it.
  final VoidCallback onLeft;

  @override
  ConsumerState<DocumentEditView> createState() => _DocumentEditViewState();
}

class _DocumentEditViewState extends ConsumerState<DocumentEditView> {
  late final _title = TextEditingController(
    text: widget.editing.isNew ? '' : widget.document.data.title,
  );
  final _text = MarkdownEditingController();
  final _undo = UndoHistoryController();
  final _focus = FocusNode();

  // Read as it opens: on the way out it is too late to.
  late final TaskDocumentRepository _repository;
  late final DocumentEditingController _editing;
  late final DomainLogger _logger;

  OpenedDocument? _opened;

  /// A heading that only repeats the title, which the page does not show twice.
  String _heading = '';
  bool _saving = false;

  /// The write Done is waiting for.
  Future<TaskDocumentWriteStatus>? _writing;
  bool _isSettled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(taskDocumentRepositoryProvider);
    _editing = ref.read(documentEditingProvider.notifier);
    _logger = ref.read(domainLoggerProvider);
    _load();
  }

  Future<void> _load() async {
    final opened = await OpenedDocument.open(_repository, widget.document);
    if (!mounted) return;
    final body = withoutRepeatedTitle(opened.markdown, opened.title);
    _heading = opened.markdown.substring(
      0,
      opened.markdown.length - body.length,
    );
    _opened = opened;
    // It may have been renamed since the page read it.
    if (!widget.editing.isNew) _title.text = opened.title;
    final line = widget.editing.line;
    _text.value = TextEditingValue(
      text: body,
      selection: TextSelection.collapsed(
        offset: line == null ? 0 : documentLineEnd(body, line),
      ),
    );
    setState(() {});
    // The field takes the cursor only once it is enabled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  String get _newTitle {
    final typed = _title.text.trim();
    if (typed.isNotEmpty) return typed;
    if (!widget.editing.isNew) {
      return _opened?.title ?? widget.document.data.title;
    }
    final first = shortTitle(withoutMarkdown(_text.text));
    return first.isEmpty ? widget.document.data.title : first;
  }

  String get _markdown {
    final renamed = _heading.isNotEmpty && _newTitle != _opened?.title;
    return '${renamed ? '# $_newTitle\n\n' : _heading}${_text.text}';
  }

  bool get _isEmpty => _title.text.trim().isEmpty && _text.text.trim().isEmpty;

  bool get _isChanged => widget.editing.isNew
      ? !_isEmpty
      : _opened?.isChangedBy(title: _newTitle, markdown: _markdown) ?? false;

  @override
  void dispose() {
    // It handles its own errors.
    if (!_isSettled) _keep().ignore();
    _title.dispose();
    _text.dispose();
    _undo.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Leaving without saying what should become of it.
  Future<void> _keep() async {
    final opened = _opened;
    final isAbandoned = widget.editing.isNew && _isEmpty;
    final isChanged = _isChanged;
    final title = _newTitle;
    final markdown = _markdown;
    final writing = _writing;
    // Nothing is changed while widgets are taken down.
    await Future<void>.value();
    if (_editing.isOn(widget.editing)) _editing.close();
    try {
      // Done was pressed already: the same words are not written twice.
      if (await writing?.catchError((_) => TaskDocumentWriteStatus.failed) ==
          TaskDocumentWriteStatus.written) {
        return;
      }
      if (isAbandoned) {
        await _repository.delete(widget.document.id);
      } else if (isChanged) {
        var status = await opened?.save(title: title, markdown: markdown);
        // Nobody is left to ask: their words go over the newer version, which
        // stays among the versions.
        if (status == TaskDocumentWriteStatus.stale) {
          status = await opened?.save(title: title, markdown: markdown);
        }
        if (status == TaskDocumentWriteStatus.failed) {
          _failed(StateError('not written'), StackTrace.current);
        }
      }
    } catch (error, stackTrace) {
      _failed(error, stackTrace);
    }
  }

  void _failed(Object error, StackTrace stackTrace) => _logger.error(
    LogDomain.persistence,
    error,
    stackTrace: stackTrace,
    subDomain: 'DocumentEditView',
    message: 'Saving a document failed',
  );

  Future<void> _leaveEmpty() async {
    if (_isSettled) return;
    final messages = context.messages;
    setState(() {
      _isSettled = true;
      _saving = true;
      _error = null;
    });
    final onLeft = widget.onLeft;
    var isGone = false;
    try {
      isGone = await _repository.delete(widget.document.id);
    } catch (error, stackTrace) {
      _failed(error, stackTrace);
    }
    if (!mounted) return;
    if (!isGone) {
      return setState(() {
        _isSettled = false;
        _saving = false;
        _error = messages.journalDeleteFailed;
      });
    }
    if (!_editing.isOn(widget.editing)) return;
    _editing.close();
    // Only once this view is gone does the page let itself be left.
    WidgetsBinding.instance.addPostFrameCallback((_) => onLeft());
  }

  Future<void> _cancel() async {
    if (_saving) return;
    final messages = context.messages;
    if (_isChanged) {
      final confirmed = await showConfirmationModal(
        context: context,
        title: messages.documentEditDiscardTitle,
        message: messages.documentEditDiscardMessage,
        confirmLabel: messages.documentEditDiscard,
      );
      if (!confirmed || !mounted) return;
    }
    if (widget.editing.isNew) return _leaveEmpty();
    _isSettled = true;
    _editing.close();
  }

  Future<void> _done() async {
    final opened = _opened;
    if (opened == null || _saving) return;
    if (widget.editing.isNew && _isEmpty) return _leaveEmpty();
    final messages = context.messages;
    setState(() {
      _saving = true;
      _error = null;
    });
    var status = TaskDocumentWriteStatus.failed;
    try {
      status = await (_writing = opened.save(
        title: _newTitle,
        markdown: _markdown,
      ));
    } catch (error, stackTrace) {
      _failed(error, stackTrace);
    }
    if (status == TaskDocumentWriteStatus.written) {
      _isSettled = true;
      // Another document may be open to be typed in by now.
      if (_editing.isOn(widget.editing)) _editing.close();
      return;
    }
    _writing = null;
    if (!mounted) return;
    setState(() {
      _saving = false;
      _error = status == TaskDocumentWriteStatus.stale
          ? messages.taskDocumentsStale
          : messages.saveFailedRetry;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final current = widget.document.data.current;
    final isLoaded = _opened != null;
    Widget column(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.spacing.step5),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kProseMeasureWidth),
          child: child,
        ),
      ),
    );
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
            child: column(
              // As high as the page's own bar and byline, so the words stay
              // where they were read.
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: TapTargets.minimum,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    DesignSystemButton(
                      key: DocumentEditViewKeys.cancel,
                      label: messages.cancelButton,
                      variant: DesignSystemButtonVariant.quiet,
                      onPressed: _saving ? null : _cancel,
                    ),
                    DesignSystemButton(
                      key: DocumentEditViewKeys.done,
                      label: messages.documentEditDone,
                      isLoading: _saving,
                      onPressed: isLoaded && !_saving ? _done : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: tokens.spacing.step2,
                bottom: tokens.spacing.step7,
              ),
              child: column(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PageTextField(
                      key: DocumentEditViewKeys.title,
                      controller: _title,
                      semanticsLabel: messages.taskDocumentsTitleLabel,
                      hintText: messages.taskDocumentsUntitled,
                      enabled: isLoaded && !_saving,
                      textInputAction: TextInputAction.next,
                      style: detailPageTitleStyle(tokens),
                    ),
                    if (current != null) ...[
                      SizedBox(height: tokens.spacing.step2),
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: TapTargets.compact,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          heightFactor: 1,
                          child: TaskDocumentByline(
                            documentKey: widget.editing.document,
                            current: current,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: tokens.spacing.step4),
                    PageTextField(
                      key: DocumentEditViewKeys.text,
                      controller: _text,
                      focusNode: _focus,
                      undoController: _undo,
                      semanticsLabel: messages.taskDocumentsTextLabel,
                      hintText: messages.taskDocumentsTextHint,
                      enabled: isLoaded && !_saving,
                      style: tokens.typography.styles.body.bodySmall.copyWith(
                        color: tokens.colors.text.highEmphasis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 0),
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.spacing.step2),
            child: column(
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error case final error?)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: tokens.typography.styles.others.caption.copyWith(
                          color: tokens.colors.alert.error.defaultColor,
                        ),
                      ),
                    ),
                  IgnorePointer(
                    ignoring: _saving,
                    child: MarkdownFormatRow(
                      controller: _text,
                      undoController: _undo,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
