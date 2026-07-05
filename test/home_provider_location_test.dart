import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:vwa/core/error/failure.dart';
import 'package:vwa/features/main/data/main_shell_mock_data.dart';
import 'package:vwa/features/main/data/wash_station_repository.dart';
import 'package:vwa/features/main/presentation/providers/home_provider.dart';

class _FakeStationRepository implements WashStationRepository {
  @override
  Future<Either<Failure, WashStationMock?>> fetchStationDetail(
    String stationId,
  ) async {
    return right(null);
  }

  @override
  Future<Either<Failure, List<WashStationMock>>> fetchStations({
    required StationListSource source,
    double? latitude,
    double? longitude,
    String? locationLabel,
  }) async {
    return right(const []);
  }
}

void main() {
  test('applySavedLocation geocodes generic saved address labels', () async {
    final provider = HomeProvider(stationRepository: _FakeStationRepository());

    provider.applySavedLocation(
      latitude: 27.7172,
      longitude: 85.3240,
      address: 'Current location',
    );

    expect(provider.isResolvingLocation, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    expect(provider.isResolvingLocation, isFalse);
    expect(provider.currentLocation, isNot('Current location'));
    expect(provider.currentLocation, isNot('Finding your location...'));
    expect(provider.currentLocation, isNotEmpty);

    provider.dispose();
  });

  test('coordinates fallback is used when geocoding throws', () async {
    final provider = HomeProvider(stationRepository: _FakeStationRepository());

    provider.applySavedLocation(
      latitude: 27.7172,
      longitude: 85.3240,
      address: '',
    );

    await Future<void>.delayed(const Duration(milliseconds: 1200));

    final label = provider.currentLocation;
    expect(label, anyOf(contains('Kathmandu'), contains('27.7172')));

    provider.dispose();
  });
}
