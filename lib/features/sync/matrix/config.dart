import 'dart:convert';

import 'package:lotti/classes/config.dart';
import 'package:lotti/features/sync/matrix/consts.dart';
import 'package:lotti/services/secure_storage.dart';

/// The persisted [MatrixConfig] as [storage] (the keychain) holds it, or null
/// when no config has been provisioned. The sync isolate's host reads it this
/// way, once, to boot the worker with it (ADR 0142).
Future<MatrixConfig?> readStoredMatrixConfig(SecureStorage storage) async {
  final configJson = await storage.read(key: matrixConfigKey);
  if (configJson == null) return null;
  return MatrixConfig.fromJson(json.decode(configJson) as Map<String, dynamic>);
}
