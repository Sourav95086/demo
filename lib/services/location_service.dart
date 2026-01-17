import 'dart:math' as math;
import '../services/data_service.dart';

/// Service for finding nearby health centers for donation/return
class LocationService {
  static final DataService _dataService = DataService.instance;

  /// Find nearby health centers that accept donations
  /// 
  /// [userLat] and [userLon] are user's current location
  /// [maxDistanceKm] is maximum distance in kilometers
  /// [centerType] can be 'Pharmacy', 'Clinic', 'NGO', or null for all
  Future<List<HealthCenter>> findNearbyCenters({
    required double userLat,
    required double userLon,
    double maxDistanceKm = 50.0,
    String? centerType,
    bool donationsOnly = true,
  }) async {
    final centers = await _dataService.getHealthCenters();
    final nearby = <HealthCenter>[];

    for (var center in centers) {
      final lat = (center['latitude'] as num?)?.toDouble();
      final lon = (center['longitude'] as num?)?.toDouble();
      final name = center['name'] as String? ?? 'Unknown';
      final type = center['type'] as String? ?? 'Unknown';
      final acceptsDonations = center['accepts_donations'] == 1 || 
                              center['accepts_donations'] == '1';

      if (lat == null || lon == null) continue;

      // Filter by type
      if (centerType != null && type != centerType) continue;

      // Filter by donations
      if (donationsOnly && !acceptsDonations) continue;

      // Calculate distance
      final distance = _calculateDistance(userLat, userLon, lat, lon);

      if (distance <= maxDistanceKm) {
        nearby.add(HealthCenter(
          name: name,
          type: type,
          latitude: lat,
          longitude: lon,
          acceptsDonations: acceptsDonations,
          distanceKm: distance,
        ));
      }
    }

    // Sort by distance
    nearby.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    return nearby;
  }

  /// Calculate distance between two coordinates using Haversine formula
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km

    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) *
            math.cos(_toRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  double _toRadians(double degrees) => degrees * (math.pi / 180.0);
}

class HealthCenter {
  final String name;
  final String type;
  final double latitude;
  final double longitude;
  final bool acceptsDonations;
  final double distanceKm;

  HealthCenter({
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.acceptsDonations,
    required this.distanceKm,
  });
}
