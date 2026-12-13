import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/ai/ai_config.dart';
import 'package:lotti/features/ai/state/document_skill_library.dart';
import 'package:lotti/features/ai/ui/inference_profile_slot_field.dart';
import 'package:lotti/features/ai/ui/settings/document_skills/document_skill_labels.dart';
import 'package:lotti/features/ai/ui/settings/form_bottom_bar.dart';
import 'package:lotti/features/ai/ui/settings/util/ai_settings_back_nav.dart';
import 'package:lotti/features/ai/ui/settings/widgets/config_error_state.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/components/textareas/design_system_textarea.dart';
import 'package:lotti/features/design_system/components/toasts/design_system_toast.dart';
import 'package:lotti/features/design_system/components/toasts/toast_messenger.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// Keys the tests find the edit page's fields and actions by.
abstract final class DocumentSkillEditKeys {
  static const name = Key('document-skill-name');
  static const when = Key('document-skill-when');
  static const instructions = Key('document-skill-instructions');
}

/// Edits writing skill [skillId] — the id documents record — or, with none,
/// creates one. Saving a default stores the user's version of it; nothing
/// here runs AI (ADR 0186).
class DocumentSkillEditPage extends ConsumerWidget {
  const new({this.skillId, super.key});

  final String? skillId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = skillId;
    if (id == null) {
      return const _DocumentSkillForm(
        skill: null,
        labels: (name: '', when: ''),
      );
    }
    // Only the first load waits; a save that reloads the library keeps the
    // form, and what was typed in it, on screen.
    final library = ref.watch(documentSkillsProvider);
    final skills = library.value;
    if (skills == null) {
      final error = library.error;
      return Scaffold(
        appBar: AppBar(leading: const _BackButton()),
        body: error == null
            ? const Center(child: CircularProgressIndicator())
            : ConfigErrorState(
                error: error,
                onRetry: () => ref.invalidate(documentSkillsProvider),
              ),
      );
    }
    final skill = skills.where((skill) => skill.id == id).firstOrNull;
    if (skill == null) {
      return Scaffold(
        appBar: AppBar(leading: const _BackButton()),
        body: Center(child: Text(context.messages.documentSkillNotFound)),
      );
    }
    return _DocumentSkillForm(
      key: ValueKey(id),
      skill: skill,
      labels: documentSkillLabels(context.messages, skill),
    );
  }
}

class _DocumentSkillForm extends ConsumerStatefulWidget {
  const new({required this.skill, required this.labels, super.key});

  /// The skill edited, or null for a new one.
  final DocumentSkill? skill;

  /// The name and when-to-use the form opens with, in the reader's words.
  final ({String name, String when}) labels;

  @override
  ConsumerState<_DocumentSkillForm> createState() => _DocumentSkillFormState();
}

class _DocumentSkillFormState extends ConsumerState<_DocumentSkillForm> {
  late final TextEditingController _name;
  late final TextEditingController _when;
  late final TextEditingController _instructions;
  late final ({String name, String when, String instructions, String? model})
  _initial;
  String? _modelId;
  bool _nameMissing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final skill = widget.skill;
    final labels = widget.labels;
    _initial = (
      name: labels.name,
      when: labels.when,
      instructions: skill?.skill.systemInstructions ?? '',
      model: skill?.skill.preferredModelId,
    );
    _name = TextEditingController(text: _initial.name)..addListener(_changed);
    _when = TextEditingController(text: _initial.when)..addListener(_changed);
    _instructions = TextEditingController(text: _initial.instructions)
      ..addListener(_changed);
    _modelId = _initial.model;
  }

  @override
  void dispose() {
    _name.dispose();
    _when.dispose();
    _instructions.dispose();
    super.dispose();
  }

  void _changed() => setState(() {
    if (_name.text.trim().isNotEmpty) _nameMissing = false;
  });

  bool get _dirty =>
      _name.text != _initial.name ||
      _when.text != _initial.when ||
      _instructions.text != _initial.instructions ||
      _modelId != _initial.model;

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    setState(() => _saving = true);
    final library = ref.read(documentSkillLibraryProvider);
    final skill = widget.skill;
    try {
      if (skill == null) {
        await library.create(
          name: name,
          description: _when.text.trim(),
          instructions: _instructions.text.trim(),
          preferredModelId: _modelId,
        );
      } else {
        await library.save(
          skill,
          name: name,
          description: _when.text.trim(),
          instructions: _instructions.text.trim(),
          preferredModelId: _modelId,
        );
      }
    } on Object {
      // Nothing was saved: keep the form, and what was typed, on screen.
      if (mounted) {
        setState(() => _saving = false);
        context.showToast(
          tone: DesignSystemToastTone.error,
          title: context.messages.commonError,
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    await popAiSettingsDetail(context);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final messages = context.messages;
    final gap = SizedBox(height: tokens.spacing.step5);
    return Scaffold(
      backgroundColor: tokens.colors.background.level01,
      appBar: AppBar(
        backgroundColor: tokens.colors.background.level01,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: const _BackButton(),
        title: Text(
          widget.skill == null
              ? messages.documentSkillCreateTitle
              : messages.documentSkillEditTitle,
          style: tokens.typography.styles.subtitle.subtitle1.copyWith(
            color: tokens.colors.text.highEmphasis,
            fontWeight: tokens.typography.weight.semiBold,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(tokens.spacing.step5),
              children: [
                DesignSystemTextInput(
                  key: DocumentSkillEditKeys.name,
                  controller: _name,
                  label: messages.documentSkillNameLabel,
                  errorText: _nameMissing
                      ? messages.documentSkillNameRequired
                      : null,
                ),
                gap,
                DesignSystemTextarea(
                  fieldKey: DocumentSkillEditKeys.when,
                  controller: _when,
                  label: messages.documentSkillWhenLabel,
                  helperText: messages.documentSkillWhenHelper,
                  minLines: 2,
                  growWithContent: true,
                ),
                gap,
                DesignSystemTextarea(
                  fieldKey: DocumentSkillEditKeys.instructions,
                  controller: _instructions,
                  label: messages.documentSkillInstructionsLabel,
                  helperText: messages.documentSkillInstructionsHelper,
                  minLines: 8,
                  growWithContent: true,
                ),
                gap,
                ModelSlotField(
                  label: messages.documentSkillModelLabel,
                  modelId: _modelId,
                  hintText: messages.documentSkillProfileModelBadge,
                  filter: _writes,
                  onModelSelected: (id) => setState(() => _modelId = id),
                ),
                gap,
                Text(
                  messages.documentSkillSyncNote,
                  style: tokens.typography.styles.body.bodySmall.copyWith(
                    color: tokens.colors.text.mediumEmphasis,
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: FormBottomBar(
              onSave: _dirty && !_saving ? _save : null,
              onCancel: () => popAiSettingsDetail(context),
              isFormValid: true,
              isDirty: _dirty,
              isLoading: _saving,
            ),
          ),
        ],
      ),
    );
  }

  /// A model a document can be written with: text in, text out.
  static bool _writes(AiConfigModel model) =>
      model.inputModalities.contains(Modality.text) &&
      model.outputModalities.contains(Modality.text);
}

class _BackButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(LottiIcons.back),
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () => popAiSettingsDetail(context),
  );
}
