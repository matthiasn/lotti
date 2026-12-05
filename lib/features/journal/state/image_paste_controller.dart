import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lotti/features/ai/helpers/automatic_image_analysis_trigger.dart';
import 'package:lotti/features/journal/repository/clipboard_images.dart';
import 'package:lotti/features/journal/repository/clipboard_repository.dart';
import 'package:lotti/logic/image_analysis_trigger.dart';
import 'package:lotti/logic/image_import.dart';

final AsyncNotifierProviderFamily<
  ImagePasteController,
  bool,
  ({String? categoryId, String? linkedFromId})
>
imagePasteControllerProvider = AsyncNotifierProvider.autoDispose
    .family<
      ImagePasteController,
      bool,
      ({String? linkedFromId, String? categoryId})
    >(
      ImagePasteController.new,
      name: 'imagePasteControllerProvider',
    );

class ImagePasteController extends AsyncNotifier<bool> {
  new([
    this._providerArgs = (linkedFromId: null, categoryId: null),
  ]);

  final ({String? linkedFromId, String? categoryId}) _providerArgs;
  String? get linkedFromId => _providerArgs.linkedFromId;
  String? get categoryId => _providerArgs.categoryId;

  @override
  Future<bool> build() => ref.watch(clipboardHasImageProvider.future);

  /// Imports the clipboard's image, linked to [linkedFromId], and hands it
  /// to [analysisTrigger], or to the automatic image analysis when none is
  /// given.
  Future<void> paste({ImageAnalysisTrigger? analysisTrigger}) async {
    final image = await readClipboardImage(
      ref.read(clipboardImageReaderProvider),
    );
    if (image == null) return;
    await importPastedImages(
      data: image.data,
      fileExtension: image.extension,
      linkedId: linkedFromId,
      categoryId: categoryId,
      analysisTrigger:
          analysisTrigger ?? ref.read(automaticImageAnalysisTriggerProvider),
    );
  }
}
