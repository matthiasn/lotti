import 'package:intl/intl.dart';
import 'package:lotti/features/ai/model_files/pinned_model_files.dart';
import 'package:lotti/features/ai/speech/tiny_asr_model_repository.dart';
import 'package:lotti/features/ai/ui/settings/widgets/speech_model_download_tile.dart';
import 'package:lotti/features/ai/util/known_models.dart';
import 'package:lotti/features/design_system/components/lists/design_system_grouped_list.dart';
import 'package:lotti/l10n/app_localizations_context.dart';
import 'package:material_ui/material_ui.dart';

/// The TinyASR provider's download on this device.
class TinyAsrModelSection extends StatelessWidget {
  const new({required this.providerId, super.key});

  final String providerId;

  @override
  Widget build(BuildContext context) {
    final messages = context.messages;
    final megabytes = NumberFormat.decimalPattern(
      messages.localeName,
    ).format((pinnedModelBytes(tinyAsrModel) / 1000000).ceil());
    return DesignSystemGroupedList(
      padding: EdgeInsets.zero,
      children: [
        SpeechModelDownloadTile(
          model: tinyAsrSpeechModels.single,
          repository: tinyAsrModelRepositoryProvider,
          providerId: providerId,
          metadata: messages.tinyAsrModelSize(megabytes),
        ),
      ],
    );
  }
}
