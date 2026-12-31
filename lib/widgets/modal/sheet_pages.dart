import 'dart:async';

import 'package:lotti/widgets/modal/modal_utils.dart';
import 'package:material_ui/material_ui.dart';

/// Builds a page's content. [done] closes the page with its result; the
/// page's back arrow, Escape and closing the sheet resolve it with null.
typedef SheetPageBuilder<T> = Widget Function(
  BuildContext context,
  ValueChanged<T> done,
);

/// A sheet whose later pages slide in from the page in front, as Wolt's
/// multi-page sheets do, rather than a second sheet stacked on top.
///
/// [show] opens the sheet on its first page. [push] opens the next page of
/// the sheet it is called from — a picker field inside the sheet — or, called
/// from outside any such sheet, a sheet of its own with the page first. So a
/// picker reads the same wherever it is opened from.
///
/// Wolt builds only the page that is showing: the first page loses its
/// widget state while a later one is open, so it keeps what the user typed
/// outside its widgets. [show]'s `onClosed` runs once the sheet is gone, to release
/// what it kept.
abstract final class SheetPages {
  /// The most pages a sheet holds, its first included. The deepest path is
  /// task details → labels → new label → its categories → new category.
  static const maxPages = 5;

  /// Opens a sheet on the page [builder] builds; completes with what the page
  /// passes to its `done`, or null when the sheet is closed.
  /// [stickyActionBarBuilder] builds the page's buttons, which stay at the
  /// sheet's bottom edge while the page scrolls.
  static Future<T?> show<T>({
    required BuildContext context,
    required SheetPageBuilder<T> builder,
    SheetPageBuilder<T>? stickyActionBarBuilder,
    String? title,
    Widget? titleWidget,
    EdgeInsets? padding,
    VoidCallback? onClosed,
  }) {
    final pages = _SheetPagesController();
    return ModalUtils.showMultiPageModal<T>(
      context: context,
      pageIndexNotifier: pages.index,
      modalDecorator: (child) => _SheetPagesScope(
        pages: pages,
        onClosed: onClosed,
        child: child,
      ),
      pageListBuilder: (modalContext) {
        pages.route = ModalRoute.of(modalContext);
        void done(T value) {
          if (pages.isOpen) Navigator.of(modalContext).pop(value);
        }

        return [
          ModalUtils.modalSheetPage(
            context: modalContext,
            title: title,
            titleWidget: titleWidget,
            showCloseButton: true,
            padding: padding,
            stickyActionBar: stickyActionBarBuilder == null
                ? null
                : Builder(
                    builder: (pageContext) =>
                        stickyActionBarBuilder(pageContext, done),
                  ),
            child: Builder(
              builder: (pageContext) => builder(pageContext, done),
            ),
          ),
          for (final (index, slot) in pages.slots.indexed)
            ModalUtils.modalSheetPage(
              context: modalContext,
              showCloseButton: true,
              padding: EdgeInsets.zero,
              onTapBack: () => pages.popTo(index),
              stickyActionBar: ValueListenableBuilder<_SheetPage?>(
                valueListenable: slot,
                builder: (context, page, _) =>
                    page?.stickyActionBarBuilder?.call(context) ??
                    const SizedBox.shrink(),
              ),
              titleWidget: ValueListenableBuilder<_SheetPage?>(
                valueListenable: slot,
                builder: (context, page, _) =>
                    page?.titleWidget ??
                    (page?.title == null
                        ? const SizedBox.shrink()
                        : ModalUtils.modalTitle(context, page!.title!)),
              ),
              child: ValueListenableBuilder<_SheetPage?>(
                valueListenable: slot,
                builder: (context, page, _) => page == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding:
                            page.padding ?? ModalUtils.defaultPadding(context),
                        child: page.builder(context),
                      ),
              ),
            ),
        ];
      },
    );
  }

  /// Whether [push] from [context] opens the next page of a sheet: the page
  /// in front, [context] with it, is unmounted until the user comes back, so
  /// its caller hands the answer on without checking `context.mounted`.
  static bool opensPage(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SheetPagesInherited>() != null;

  /// Opens [builder]'s page next in the sheet [context] is in, or in a sheet
  /// of its own outside one; completes with what the page passes to its
  /// `done`, or null when the user goes back or closes the sheet.
  static Future<T?> push<T>({
    required BuildContext context,
    required SheetPageBuilder<T> builder,
    SheetPageBuilder<T>? stickyActionBarBuilder,
    String? title,
    Widget? titleWidget,
    EdgeInsets? padding,
  }) {
    final scope = context.getInheritedWidgetOfExactType<_SheetPagesInherited>();
    if (scope == null) {
      return show<T>(
        context: context,
        builder: builder,
        stickyActionBarBuilder: stickyActionBarBuilder,
        title: title,
        titleWidget: titleWidget,
        padding: padding,
      );
    }
    return scope.pages.push<T>(
      builder: builder,
      stickyActionBarBuilder: stickyActionBarBuilder,
      title: title,
      titleWidget: titleWidget,
      padding: padding,
    );
  }
}

class _SheetPage {
  new({
    required this.builder,
    required this.completer,
    this.stickyActionBarBuilder,
    this.title,
    this.titleWidget,
    this.padding,
  });

  final WidgetBuilder builder;
  final WidgetBuilder? stickyActionBarBuilder;
  final Completer<Object?> completer;
  final String? title;
  final Widget? titleWidget;
  final EdgeInsets? padding;
}

class _SheetPagesController {
  final ValueNotifier<int> index = ValueNotifier(0);

  /// The sheet's route, to tell a sheet on its way out from an open one.
  ModalRoute<Object?>? route;

  bool get isOpen => route?.isActive ?? true;

  /// Pages two onwards; each keeps its last page through the slide back.
  final List<ValueNotifier<_SheetPage?>> slots = [
    for (var i = 1; i < SheetPages.maxPages; i++)
      ValueNotifier<_SheetPage?>(null),
  ];

  Future<T?> push<T>({
    required SheetPageBuilder<T> builder,
    SheetPageBuilder<T>? stickyActionBarBuilder,
    String? title,
    Widget? titleWidget,
    EdgeInsets? padding,
  }) {
    final depth = index.value + 1;
    assert(
      depth < SheetPages.maxPages,
      'A sheet holds at most ${SheetPages.maxPages} pages.',
    );
    final completer = Completer<Object?>();
    void done(T value) {
      // An answer that arrives after the user went back or closed the sheet
      // must not move the page they are on now.
      if (completer.isCompleted) return;
      completer.complete(value);
      // A sheet already closing leaves with the page it shows.
      if (isOpen) popTo(depth - 1);
    }

    slots[depth - 1].value = _SheetPage(
      builder: (context) => builder(context, done),
      stickyActionBarBuilder: stickyActionBarBuilder == null
          ? null
          : (context) => stickyActionBarBuilder(context, done),
      completer: completer,
      title: title,
      titleWidget: titleWidget,
      padding: padding,
    );
    index.value = depth;
    return completer.future.then((value) => value as T?);
  }

  /// Shows page [depth]; the pages after it resolve with null if still open.
  void popTo(int depth) {
    _resolveFrom(depth);
    index.value = depth;
  }

  void _resolveFrom(int depth) {
    for (final slot in slots.skip(depth)) {
      final completer = slot.value?.completer;
      if (completer != null && !completer.isCompleted) completer.complete();
    }
  }

  // The sheet is gone: resolve what is open, without moving its pages.
  void dispose() {
    _resolveFrom(0);
    index.dispose();
    for (final slot in slots) {
      slot.dispose();
    }
  }
}

/// Holds the sheet's pages for [SheetPages.push], steps back a page on
/// Escape or the system back while a later page shows, and releases the
/// pages once the sheet is gone — Wolt completes the route before its
/// reverse transition has unmounted the pages.
class _SheetPagesScope extends StatefulWidget {
  const new({required this.pages, required this.child, this.onClosed});

  final _SheetPagesController pages;
  final VoidCallback? onClosed;
  final Widget child;

  @override
  State<_SheetPagesScope> createState() => _SheetPagesScopeState();
}

class _SheetPagesScopeState extends State<_SheetPagesScope> {
  @override
  void dispose() {
    widget.pages.dispose();
    widget.onClosed?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SheetPagesInherited(
    pages: widget.pages,
    child: ValueListenableBuilder<int>(
      valueListenable: widget.pages.index,
      child: widget.child,
      builder: (context, index, child) => PopScope<Object?>(
        canPop: index == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && widget.pages.index.value > 0) {
            widget.pages.popTo(widget.pages.index.value - 1);
          }
        },
        child: child!,
      ),
    ),
  );
}

class _SheetPagesInherited extends InheritedWidget {
  const new({required this.pages, required super.child});

  final _SheetPagesController pages;

  @override
  bool updateShouldNotify(_SheetPagesInherited oldWidget) =>
      pages != oldWidget.pages;
}
