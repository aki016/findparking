import 'package:latlong2/latlong.dart';

enum ParkingType { offStreet, meter }

class Parking {
  final int id;
  final ParkingType type;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final int maxPrice;
  final int hourlyPrice;
  final bool vacant;
  final int capacity;
  final bool highRoof;
  final String? nightRate;
  final int? nightMax;
  final String? nightHours;

  double distanceVal = 0;
  String distance = '計算中...';
  double valueScore = 0;
  bool isBestValue = false;

  LatLng get latLng => LatLng(lat, lng);

  Parking({
    required this.id,
    required this.type,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.maxPrice,
    required this.hourlyPrice,
    required this.vacant,
    required this.capacity,
    required this.highRoof,
    this.nightRate,
    this.nightMax,
    this.nightHours,
  });

  bool get isMeter => type == ParkingType.meter;
}
