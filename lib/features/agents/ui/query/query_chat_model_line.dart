import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/agents/query/query_chat_model.dart';
import 'package:lotti/features/agents/query/query_chat_providers.dart';
import 'package:lotti/features/ai/ui/widgets/model_choice.dart';
import 'package:material_ui/material_ui.dart';

/// Which model answers in the chats of [chatKey], and where the words go; a tap
/// picks another one, under [title]. The same choice wherever it is shown.
class QueryChatModelLine extends ConsumerWidget {
  const new({
    required this.chatKey,
    required this.title,
    this.isAnswerer = false,
    super.key,
  });

  final QueryChatKey chatKey;
  final String title;

  /// Whether the line says that the model answers ([ModelChoiceLine.isAnswerer]).
  final bool isAnswerer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(queryChatProfileProvider(chatKey)).value;
    final usual = ref
        .watch(queryProfileProvider(chatKey))
        .value
        ?.effectiveChatModel;
    if (profile == null) return const SizedBox.shrink();
    return ModelChoiceLine(
      model: profile.effectiveChatModel,
      provider: profile.effectiveChatProvider,
      isAnswerer: isAnswerer,
      onTap: () async {
        final choice = ref.read(
          queryChatModelChoiceProvider(chatKey.scope).notifier,
        );
        final chosen = await showModelChoice(
          context,
          title: title,
          selectedId: profile.effectiveChatModel?.id,
          usualId: usual?.id,
        );
        if (chosen == null) return;
        await choice.choose(chosen == usual?.id ? null : chosen);
      },
    );
  }
}
