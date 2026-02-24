import 'dart:math';
import 'package:latlong2/latlong.dart';
import '../models/parking.dart';

class ParkingService {
  static const _names = [
    'タイムズ',
    '三井のリパーク',
    'NPC24H',
    'ショウワパーク',
    'アットパーク',
    'パラカ',
  ];

  static List<Parking> generateDummyParking(
    double centerLat,
    double centerLng,
    double radiusKm,
  ) {
    const count = 20;
    final random = Random();
    final data = <Parking>[];

    final r = radiusKm * 0.009;
    for (var i = 0; i < count; i++) {
      final lat = centerLat + (random.nextDouble() - 0.5) * 2 * r;
      final lng = centerLng + (random.nextDouble() - 0.5) * 2 * r;
      final isMeter = random.nextDouble() < 0.25;

      if (isMeter) {
        data.add(Parking(
          id: i,
          type: ParkingType.meter,
          name: 'パーキング・メーター',
          address: '東京都某所 路上',
          lat: lat,
          lng: lng,
          maxPrice: 0,
          hourlyPrice: 300,
          vacant: random.nextDouble() > 0.4,
          capacity: random.nextInt(5) + 1,
          highRoof: true,
          nightRate: '夜間休止',
        ));
      } else {
        final maxPrice = (random.nextInt(18) + 8) * 100;
        final hPrice = (random.nextInt(9) + 2) * 100;
        data.add(Parking(
          id: i,
          type: ParkingType.offStreet,
          name: '${_names[random.nextInt(_names.length)]} 第${i + 1}',
          address: '東京都某所',
          lat: lat,
          lng: lng,
          maxPrice: maxPrice,
          hourlyPrice: hPrice,
          vacant: random.nextDouble() > 0.3,
          capacity: random.nextInt(30) + 5,
          highRoof: random.nextDouble() > 0.4,
          nightMax: 500,
          nightHours: '22:00 - 08:00',
        ));
      }
    }
    return data;
  }

  static double _distanceMeters(LatLng a, LatLng b) {
    const p = 0.017453292519943295;
    final t = (1 - cos((b.latitude - a.latitude) * p)) / 2 +
        cos(a.latitude * p) * cos(b.latitude * p) * (1 - cos((b.longitude - a.longitude) * p)) / 2;
    return 12742000 * asin(sqrt(t)); // 2 * R * asin...
  }

  static List<Parking> processParkingList(
    List<Parking> raw,
    LatLng userPosition,
  ) {
    for (final p in raw) {
      final d = _distanceMeters(userPosition, p.latLng);
      p.distanceVal = d;
      p.distance = d < 1000 ? '${d.round()}m' : '${(d / 1000).toStringAsFixed(1)}km';
    }

    final maxP = raw.map((p) => p.maxPrice).reduce(max).toDouble();
    final maxD = raw.map((p) => p.distanceVal).reduce(max);
    if (maxP > 0 && maxD > 0) {
      for (final p in raw) {
        final priceScore = p.maxPrice / maxP;
        final distScore = p.distanceVal / maxD;
        p.valueScore = priceScore * 0.6 + distScore * 0.4;
      }
      final minScore = raw.map((p) => p.valueScore).reduce(min);
      for (final p in raw) {
        p.isBestValue = (p.valueScore == minScore);
      }
    }

    final sorted = List<Parking>.from(raw)..sort((a, b) => a.maxPrice.compareTo(b.maxPrice));
    return sorted;
  }
}
