import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lotti/features/sync/sync_service.dart';

/// Provides the configured [SyncService], the sync isolate's proxy. Must be
/// overridden in [ProviderScope].
final matrixServiceProvider = Provider<SyncService>(
  (ref) => throw UnimplementedError(
    'matrixServiceProvider must be overridden before use.',
  ),
  name: 'matrixServiceProvider',
);
