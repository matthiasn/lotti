import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/opened_document.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_editing_controller.dart';
import 'package:lotti/features/documents/ui/widgets/markdown_text_field.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/services/domain_logging.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the editor's controls by.
abstract final class TaskDocumentEditorKeys {
  static const titleField = Key('task-document-editor-title');
  static const textField = Key('task-document-editor-text');
  static const save = Key('task-document-editor-save');
}

/// Opens the editor for [document] of task [taskId], or for the report of an
/// event, which names the sheet with [title]. A task's documents are typed on
/// their own page (`DocumentEditView`).
///
/// Without a [document] the form opens empty under [newTitle], and [create] makes
/// the document once there is a text to save.
Future<void> showTaskDocumentEditor(
  BuildContext context, {
  required String taskId,
  required TaskDocumentEntry? document,
  String? title,
  Future<TaskDocumentEntry?> Function()? create,
  String newTitle = '',
}) => ModalUtils.showSinglePageModal<void>(
  context: context,
  title: title ?? context.messages.taskDocumentsEdit,
  // The Save button is part of the form, not a sticky bar: the sheet's
  // default bottom inset would add a second gap below it.
  padding: EdgeInsets.all(context.designTokens.spacing.step5),
  builder: (_) => TaskDocumentEditor(
    taskId: taskId,
    document: document,
    create: create,
    newTitle: newTitle,
  ),
);

/// A document's title and its markdown text, saved as the user's own
/// version (ADR 0167).
///
/// The report of an event and the chapter of a month are written here; a task's
/// document is typed on its own page. How a save goes is [OpenedDocument]'s: one
/// that is refused keeps the form open with the user's text, and says so.
class TaskDocumentEditor extends ConsumerStatefulWidget {
  const new({
    required this.taskId,
    required this.document,
    this.create,
    this.newTitle = '',
    super.key,
  }) : assert(
         document != null || create != null,
         'a new document needs a way to be created',
       );

  final String taskId;

  /// The document to edit; null for one that is not there yet.
  final TaskDocumentEntry? document;

  /// Makes the document of a first text, called [newTitle] in the form.
  final Future<TaskDocumentEntry?> Function()? create;
  final String newTitle;

  @override
  ConsumerState<TaskDocumentEditor> createState() => _TaskDocumentEditorState();
}

class _TaskDocumentEditorState extends ConsumerState<TaskDocumentEditor> {
  late final TextEditingController _title = TextEditingController(
    text: widget.document?.data.title ?? widget.newTitle,
  );
  final _text = MarkdownEditingController();
  final _undo = UndoHistoryController();

  /// What a save is written over; null until there is a document.
  OpenedDocument? _opened;
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _title.addListener(_onChanged);
    if (widget.document == null) _text.addListener(_onChanged);
    _load();
  }

  void _onChanged() => setState(() {});

  Future<void> _load() async {
    final document = widget.document;
    if (document == null) {
      _loaded = true;
      return;
    }
    final opened = await OpenedDocument.open(
      ref.read(taskDocumentRepositoryProvider),
      document,
    );
    if (!mounted) return;
    _opened = opened;
    _title.text = opened.title;
    _text.text = opened.markdown;
    setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _title
      ..removeListener(_onChanged)
      ..dispose();
    _text.dispose();
    _undo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final messages = context.messages;
    final title = _title.text.trim();
    final text = _text.text;
    final repository = ref.read(taskDocumentRepositoryProvider);
    setState(() {
      _saving = true;
      _error = null;
    });

    final logger = ref.read(domainLoggerProvider);
    String? error;
    try {
      if (_opened == null) {
        final created = await widget.create!();
        if (created != null) {
          _opened = OpenedDocument.created(repository, created);
        }
      }
      error = switch (await _opened?.save(title: title, markdown: text)) {
        TaskDocumentWriteStatus.written => null,
        TaskDocumentWriteStatus.stale => messages.taskDocumentsStale,
        TaskDocumentWriteStatus.missing ||
        TaskDocumentWriteStatus.failed ||
        null => messages.saveFailedRetry,
      };
    } catch (exception, stackTrace) {
      // The text stays in the form, to be saved again.
      logger.error(
        LogDomain.persistence,
        exception,
        stackTrace: stackTrace,
        subDomain: 'TaskDocumentEditor',
        message: 'Saving a document failed',
      );
      error = messages.saveFailedRetry;
    }

    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final canSave =
        _loaded &&
        !_saving &&
        _title.text.trim().isNotEmpty &&
        // A document that is not there yet needs something to say.
        (widget.document != null || _text.text.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesignSystemTextInput(
          key: TaskDocumentEditorKeys.titleField,
          controller: _title,
          label: messages.taskDocumentsTitleLabel,
          enabled: _loaded,
          // In a sheet, as the text field below it is.
          filled: false,
          textCapitalization: TextCapitalization.sentences,
        ),
        SizedBox(height: tokens.spacing.step4),
        PageTextField(
          key: TaskDocumentEditorKeys.textField,
          controller: _text,
          undoController: _undo,
          semanticsLabel: messages.taskDocumentsTextLabel,
          hintText: messages.taskDocumentsTextHint,
          enabled: _loaded,
          style: tokens.typography.styles.body.bodySmall.copyWith(
            color: tokens.colors.text.highEmphasis,
          ),
        ),
        SizedBox(height: tokens.spacing.step4),
        MarkdownFormatRow(controller: _text, undoController: _undo),
        if (_error case final error?)
          Text(
            error,
            style: tokens.typography.styles.others.caption.copyWith(
              color: tokens.colors.alert.error.defaultColor,
            ),
          ),
        SizedBox(height: tokens.spacing.step5),
        Align(
          alignment: Alignment.centerRight,
          child: DesignSystemButton(
            key: TaskDocumentEditorKeys.save,
            label: messages.saveButton,
            isLoading: _saving,
            onPressed: canSave ? _save : null,
          ),
        ),
      ],
    );
  }
}
