import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/design_system/theme/breakpoints.dart';
import 'package:lotti/features/design_system/theme/design_tokens.dart';
import 'package:lotti/features/front_agent/state/front_listen_on_open.dart';
import 'package:lotti/features/front_agent/ui/front_chat_pane.dart';
import 'package:lotti/widgets/misc/wolt_modal_config.dart';
import 'package:lotti/widgets/modal/modal_escape_scope.dart';
import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the companion over the app, as History opens: behind the shared
/// scrim, a large panel on a desktop window and the whole screen on a phone
/// — her own surface, never an eleventh tab.
///
/// On the root navigator, so the same call serves the sidebar, the phone
/// launcher and the keyboard command. Escape asks the pane to go back first
/// (the list, then the inbox) before it closes her.
Future<void> showFrontChat(BuildContext context) => showDialog<void>(
  context: context,
  // The route's SafeArea would leave a strip of barrier over a phone's status
  // bar and home indicator: her surface keeps clear of them itself.
  useSafeArea: false,
  barrierColor: ModalUtils.getModalBarrierColor(
    isDark: Theme.of(context).brightness == Brightness.dark,
    context: context,
  ),
  routeSettings: const RouteSettings(name: frontChatRouteName),
  builder: (_) => const FrontChatSurface(),
);

/// The name of her surface's route, by which a second request to open her
/// finds her already in front.
const frontChatRouteName = 'front-chat';

/// Opens her to be spoken to: her chat comes up already listening, as if the
/// microphone had been tapped. Where she is already in front, she is left as
/// she is — one tap from listening — rather than opened twice.
Future<void> showFrontChatListening(
  BuildContext context,
  FrontListenOnOpen listen,
) async {
  var inFront = false;
  Navigator.of(context, rootNavigator: true).popUntil((route) {
    inFront = route.settings.name == frontChatRouteName;
    return true;
  });
  if (inFront) return;
  listen.request();
  try {
    await showFrontChat(context);
  } finally {
    listen.clear();
  }
}

/// Opens her listening over a context: [showFrontChatListening] with this
/// scope's request, as a provider so a caller above the pages — the home
/// screen widget's host — is tested without her whole surface.
final frontChatListeningOpenerProvider =
    Provider<Future<void> Function(BuildContext context)>(
      (ref) =>
          (context) => showFrontChatListening(
            context,
            ref.read(frontListenOnOpenProvider),
          ),
    );

/// Her surface: the whole screen below the page breakpoint, else a panel up
/// to the detail measure, inset from the window; on a desktop-width window
/// her conversations sit beside the one open, as in a ChatGPT or Claude
/// window.
class FrontChatSurface extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.designTokens;
    final window = MediaQuery.sizeOf(context);
    void close() => Navigator.of(context).pop();
    // Read here, above the dialog: it pads by the keyboard and removes the
    // inset from everything it holds.
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    // The composer's field needs a Material ancestor; the Scaffold also keeps
    // the keyboard inset honest on a phone.
    Widget pane({double? listWidth, bool underSystemBars = false}) {
      final chat = FrontChatPane(
        onClose: close,
        listWidth: listWidth,
        keyboardUp: keyboardUp,
      );
      return ModalEscapeScope(
        // Full screen, its ground runs under the system bars and what it
        // draws stays clear of them.
        child: Scaffold(body: underSystemBars ? SafeArea(child: chat) : chat),
      );
    }

    if (window.width < WoltModalConfig.pageBreakpoint) {
      return Dialog.fullscreen(child: pane(underSystemBars: true));
    }
    final inset = tokens.spacing.step6;
    final width = (window.width - 2 * inset).clamp(0.0, kDetailContentMaxWidth);
    // A panel stands clear of the system bars, inset from the window.
    final padding = MediaQuery.paddingOf(context);
    return Dialog(
      insetPadding: EdgeInsets.all(inset) + padding,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radii.m),
      ),
      child: SizedBox(
        width: width,
        height: window.height - 2 * inset - padding.vertical,
        child: pane(
          listWidth: isDesktopLayout(context)
              ? width * FrontChatPane.listShare
              : null,
        ),
      ),
    );
  }
}
