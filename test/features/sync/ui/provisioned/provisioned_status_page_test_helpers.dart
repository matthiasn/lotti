import 'package:lotti/features/sync/models/sync_device_info.dart';
import 'package:lotti/features/sync/state/matrix_unverified_provider.dart';
import 'package:lotti/features/sync/state/sync_devices_provider.dart';

class FakeMatrixUnverifiedController extends MatrixUnverifiedController {
  new(this.devices);

  final List<SyncDeviceInfo> devices;

  @override
  Future<List<SyncDeviceInfo>> build() async => devices;
}

class FakeSyncDevicesController extends SyncDevicesController {
  new(this.devices);

  final List<SyncDeviceInfo> devices;

  @override
  Future<List<SyncDeviceInfo>> build() async => devices;
}

/// Counts how many times [build] runs so tests can assert that the provider
/// was invalidated (re-built) by code under test.
class CountingMatrixUnverifiedController extends MatrixUnverifiedController {
  new(this.devices, this.buildCount);

  final List<SyncDeviceInfo> devices;
  final List<int> buildCount;

  @override
  Future<List<SyncDeviceInfo>> build() async {
    buildCount[0]++;
    return devices;
  }
}
