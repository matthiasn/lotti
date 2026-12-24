import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/classes/task_document_data.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/documents/repository/task_document_repository.dart';
import 'package:lotti/features/documents/state/task_document_providers.dart';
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
/// event, which names the sheet with [title]. A task's new document is added
/// through `showNewDocumentSheet`.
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
/// The text opens on the document's current version, and saving writes a
/// new version over exactly that one: when the document moved on meanwhile
/// — another device, or a version the agent wrote — the save is refused
/// and the form stays open with the user's text, saying so. Saving again is
/// then the user's choice to keep their text: it is written over the newer
/// version, which stays in the history, so nothing is lost on either side.
/// Nothing is written when nothing changed. A new title is a version too, so
/// the history has it.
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
  final TextEditingController _text = TextEditingController();

  /// The version the text was loaded from, which a save is written over.
  String? _baseVersionId;
  String _loadedText = '';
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

  /// What `create` made, so that saving again does not make another.
  TaskDocumentEntry? _created;

  Future<void> _load() async {
    final document = widget.document;
    if (document == null) {
      _loaded = true;
      return;
    }
    final repository = ref.read(taskDocumentRepositoryProvider);
    // Read again rather than trusting the row the list handed over: the
    // version the form opens on is the one a save must be written over.
    final stored = await repository.document(document.id) ?? document;
    final version = await repository.currentVersion(stored);
    _baseVersionId = version?.id;
    _loadedText = version?.data.markdown ?? '';
    _text.text = _loadedText;
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _title
      ..removeListener(_onChanged)
      ..dispose();
    _text.dispose();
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
      final document = widget.document ?? (_created ??= await widget.create!());
      final newTitle = title == document?.data.title ? null : title;
      if (document == null) {
        error = messages.saveFailedRetry;
      } else if (newTitle != null || text != _loadedText) {
        final status = text == _loadedText
            ? await repository.rename(document.id, title)
            : (await repository.writeVersion(
                documentId: document.id,
                markdown: text,
                author: TaskDocumentAuthor.user,
                baseVersionId: _baseVersionId,
                title: newTitle,
              )).status;
        switch (status) {
          case TaskDocumentWriteStatus.written:
            break;
          case TaskDocumentWriteStatus.stale:
            // The text stays in the form, and the next save is written over
            // the version that landed meanwhile — which stays in the history —
            // rather than refused for good.
            _baseVersionId = (await repository.document(
              document.id,
            ))?.data.current?.id;
            error = messages.taskDocumentsStale;
          case TaskDocumentWriteStatus.missing:
          case TaskDocumentWriteStatus.failed:
            error = messages.saveFailedRetry;
        }
      }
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
        DesignSystemTextarea(
          fieldKey: TaskDocumentEditorKeys.textField,
          controller: _text,
          label: messages.taskDocumentsTextLabel,
          hintText: messages.taskDocumentsTextHint,
          errorText: _error,
          enabled: _loaded,
          minLines: 10,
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
