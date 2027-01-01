import 'package:halal_map_polskie/core/location/location_service.dart';

/// Scripted [LocationService] for tests: returns a fixed position, or null to
/// simulate denied / services-off / no-fix. Change [result] to simulate the
/// user allowing location later.
class FakeLocationService implements LocationService {
  FakeLocationService(this.result);

  LatLng? result;

  @override
  Future<LatLng?> currentLatLng() async => result;
}
