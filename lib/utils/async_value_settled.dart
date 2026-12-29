import 'package:flutter_riverpod/flutter_riverpod.dart';

extension AsyncValueSettled<T> on AsyncValue<T> {
  /// Whether the first read has ended, in a value or an error. Stays true
  /// while the value is read again.
  bool get isSettled => hasValue || hasError;
}
