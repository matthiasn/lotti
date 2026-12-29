import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

/// Shows [loading] until everything that decides the layout of [child] has
/// been read once, so a page's sections arrive together instead of pushing
/// each other down one by one.
///
/// It opens once per [subject] and stays open: a reload never brings
/// [loading] back. After [limit] it opens whatever [ready] says, so a slow
/// read can delay a page but never keep it.
class FirstLoadHold extends ConsumerStatefulWidget {
  const new({
    required this.subject,
    required this.ready,
    required this.loading,
    required this.child,
    super.key,
  });

  static const limit = Duration(milliseconds: 600);

  /// What the page is about. Another one is a first load again.
  final Object subject;
  final ProviderListenable<bool> ready;
  final Widget loading;
  final Widget child;

  @override
  ConsumerState<FirstLoadHold> createState() => _FirstLoadHoldState();
}

class _FirstLoadHoldState extends ConsumerState<FirstLoadHold> {
  bool _isOpen = false;
  Timer? _limit;

  @override
  void initState() {
    super.initState();
    _startLimit();
  }

  @override
  void didUpdateWidget(FirstLoadHold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subject == widget.subject) return;
    _isOpen = false;
    _startLimit();
  }

  @override
  void dispose() {
    _limit?.cancel();
    super.dispose();
  }

  void _startLimit() {
    _limit?.cancel();
    _limit = Timer(FirstLoadHold.limit, () => setState(() => _isOpen = true));
  }

  @override
  Widget build(BuildContext context) {
    if (!_isOpen && ref.watch(widget.ready)) {
      _isOpen = true;
      _limit?.cancel();
    }
    return _isOpen ? widget.child : widget.loading;
  }
}
