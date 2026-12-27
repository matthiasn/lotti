import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/classes/journal_entities.dart';
import 'package:lotti/features/design_system/components/buttons/design_system_button.dart';
import 'package:lotti/features/design_system/components/inputs/design_system_text_input.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:lotti/providers/service_providers.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// How many liked an imported post, or the way to say so where the export did
/// not. A tap changes it.
class SocialPostLikes extends StatelessWidget {
  const new(this.post, {super.key});

  final SocialPostEntry post;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final likes = post.data.likes;
    return DesignSystemButton(
      label: likes == null
          ? messages.socialPostAddLikes
          : messages.socialPostLikes(likes),
      leadingIcon: LottiIcons.favorite,
      variant: DesignSystemButtonVariant.tertiary,
      size: DesignSystemButtonSize.dense,
      alignsLabelToLeadingEdge: true,
      onPressed: () => ModalUtils.showSinglePageModal<void>(
        context: context,
        title: messages.socialPostLikesTitle,
        builder: (_) => _LikesForm(post),
      ),
    );
  }
}

class _LikesForm extends ConsumerStatefulWidget {
  const new(this.post);

  final SocialPostEntry post;

  @override
  ConsumerState<_LikesForm> createState() => _LikesFormState();
}

class _LikesFormState extends ConsumerState<_LikesForm> {
  late final _text = TextEditingController(
    text: widget.post.data.likes?.toString(),
  );
  String? _error;
  bool _isSaving = false;

  /// Digits, also in groups of three as a platform writes them: "1,234".
  static final _number = RegExp(r"^\d{1,3}([.,'’\s]\d{3}){0,2}$|^\d{1,9}$");

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final messages = context.messages;
    final text = _text.text.trim();
    if (text.isNotEmpty && !_number.hasMatch(text)) {
      setState(() => _error = messages.socialPostLikesInvalid);
      return;
    }
    final likes = int.tryParse(text.replaceAll(RegExp(r'\D'), ''));
    setState(() => _isSaving = true);
    final isSaved = await ref
        .read(persistenceLogicProvider)
        .updateEntity(
          widget.post.meta.id,
          (post) => post is SocialPostEntry
              ? post.copyWith(data: post.data.copyWith(likes: likes))
              : null,
        );
    if (!mounted) return;
    if (isSaved) return Navigator.of(context).pop();
    setState(() {
      _isSaving = false;
      _error = messages.saveFailedRetry;
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.designTokens.spacing.step5,
      children: [
        DesignSystemTextInput(
          controller: _text,
          semanticsLabel: messages.socialPostLikesTitle,
          helperText: messages.socialPostLikesHint,
          errorText: _error,
          keyboardType: TextInputType.number,
          autofocus: true,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _save(),
        ),
        DesignSystemButton(
          label: messages.saveButton,
          onPressed: _isSaving ? null : _save,
          fullWidth: true,
        ),
      ],
    );
  }
}
