import 'dart:async';
import 'dart:math' show cos, sin, asin;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/parking.dart';
import '../services/geocoding_service.dart';
import '../services/parking_service.dart';
import '../services/route_service.dart';
import '../theme/app_theme.dart';
import '../widgets/parking_card_item.dart';
import '../widgets/parking_detail_sheet.dart';
import '../widgets/search_area.dart';

enum FilterType { all, highroof, cheap, vacant, meter }
enum SortType { price, distance }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _defaultCenter = LatLng(35.6812, 139.7671); // 東京駅

  final MapController _mapController = MapController();
  final _searchController = TextEditingController();

  LatLng _currentPosition = _defaultCenter;
  List<Parking> _parkingData = [];
  int? _selectedCardIndex;
  FilterType _filter = FilterType.all;
  SortType _sort = SortType.price;
  double _radiusKm = 2.0;
  bool _loading = true;
  String _loadingMessage = '現在地周辺の駐車場を探しています...';
  bool _showReSearchButton = false;
  List<LatLng>? _routePolyline;

  @override
  void initState() {
    super.initState();
    _initLocationAndSearch();
  }

  Future<void> _initLocationAndSearch() async {
    await Future.delayed(const Duration(milliseconds: 1000));
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: Duration(seconds: 3)),
      );
      if (mounted) {
        setState(() {
          _currentPosition = LatLng(pos.latitude, pos.longitude);
        });
      }
    } catch (_) {}
    if (mounted) _startApp();
    Timer(const Duration(milliseconds: 3500), () {
      if (mounted && _loading) _startApp();
    });
  }

  void _startApp() {
    if (!mounted) return;
    setState(() {
      _loading = false;
      _loadingMessage = '現在地周辺の駐車場を探しています...';
    });
    _updateMapLocation();
    _searchParking();
  }

  void _updateMapLocation() {
    _mapController.move(_currentPosition, 15);
  }

  void _searchParking() {
    final raw = ParkingService.generateDummyParking(
      _currentPosition.latitude,
      _currentPosition.longitude,
      _radiusKm,
    );
    final processed = ParkingService.processParkingList(raw, _currentPosition);
    setState(() {
      _parkingData = processed;
      _selectedCardIndex = null;
      _routePolyline = null;
      if (_sort == SortType.price) {
        _parkingData.sort((a, b) => a.maxPrice.compareTo(b.maxPrice));
      } else {
        _parkingData.sort((a, b) => a.distanceVal.compareTo(b.distanceVal));
      }
    });
  }

  List<Parking> get _filteredParking {
    switch (_filter) {
      case FilterType.all:
        return _parkingData;
      case FilterType.highroof:
        return _parkingData.where((p) => p.highRoof).toList();
      case FilterType.cheap:
        return _parkingData.where((p) => p.maxPrice > 0).toList();
      case FilterType.vacant:
        return _parkingData.where((p) => p.vacant).toList();
      case FilterType.meter:
        return _parkingData.where((p) => p.isMeter).toList();
    }
  }

  void _onMapMove() {
    final center = _mapController.camera.center;
    final dist = _distanceMeters(center, _currentPosition);
    setState(() => _showReSearchButton = dist > 300);
  }

  double _distanceMeters(LatLng a, LatLng b) {
    const p = 0.017453292519943295;
    final dlat = (b.latitude - a.latitude) * p;
    final dlon = (b.longitude - a.longitude) * p;
    final x = sin(dlat / 2) * sin(dlat / 2) + cos(a.latitude * p) * cos(b.latitude * p) * sin(dlon / 2) * sin(dlon / 2);
    final y = 2 * asin(x.clamp(0.0, 1.0));
    return 6371000 * y;
  }

  Future<void> _executeSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _loading = true;
      _loadingMessage = '「$query」を検索中...';
    });
    try {
      final result = await GeocodingService.search(query);
      if (!mounted) return;
      if (result != null) {
        setState(() {
          _currentPosition = LatLng(result.lat, result.lng);
          _showReSearchButton = false;
        });
        _mapController.move(_currentPosition, 15);
        _searchParking();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('場所が見つかりませんでした。')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('検索エラー: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _searchThisArea() {
    final center = _mapController.camera.center;
    setState(() {
      _currentPosition = center;
      _showReSearchButton = false;
    });
    _updateMapLocation();
    _searchParking();
  }

  void _changeRadius(double km) {
    setState(() => _radiusKm = km);
    _updateMapLocation();
    _searchParking();
    if (_sort == SortType.price) {
      setState(() => _parkingData.sort((a, b) => a.maxPrice.compareTo(b.maxPrice)));
    } else {
      setState(() => _parkingData.sort((a, b) => a.distanceVal.compareTo(b.distanceVal)));
    }
  }

  void _sortBy(SortType type) {
    setState(() {
      _sort = type;
      if (type == SortType.price) {
        _parkingData.sort((a, b) => a.maxPrice.compareTo(b.maxPrice));
      } else {
        _parkingData.sort((a, b) => a.distanceVal.compareTo(b.distanceVal));
      }
    });
  }

  void _goToMyLocation() {
    _mapController.move(_currentPosition, 15);
  }

  void _onCardTap(int indexInFiltered, Parking parking) {
    _mapController.move(parking.latLng, 16);
    setState(() => _selectedCardIndex = _parkingData.indexOf(parking));
  }

  Future<void> _navigateTo(Parking parking) async {
    setState(() {
      _loading = true;
      _loadingMessage = 'ルートを計算中...';
    });
    try {
      final coords = await RouteService.getDrivingRoute(
        _currentPosition.latitude,
        _currentPosition.longitude,
        parking.lat,
        parking.lng,
      );
      if (!mounted) return;
      if (coords != null && coords.isNotEmpty) {
        final polyline = coords.map((c) => LatLng(c[1], c[0])).toList();
        setState(() {
          _routePolyline = polyline;
          _loading = false;
        });
        _fitBoundsToRoute(polyline);
        final summary = await RouteService.getRouteSummary(
          _currentPosition.latitude,
          _currentPosition.longitude,
          parking.lat,
          parking.lng,
        );
        if (mounted && summary != null) {
          _showRouteSnackBar(summary.distance, summary.duration, parking);
        }
      } else {
        setState(() => _loading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('ルートの取得に失敗しました。')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ルート計算エラー: $e')),
        );
      }
    }
  }

  void _fitBoundsToRoute(List<LatLng> polyline) {
    if (polyline.isEmpty) return;
    double minLat = polyline.first.latitude, maxLat = minLat;
    double minLng = polyline.first.longitude, maxLng = minLng;
    for (final p in polyline) {
      if (p.latitude < minLat) minLat = p.latitude;
      if (p.latitude > maxLat) maxLat = p.latitude;
      if (p.longitude < minLng) minLng = p.longitude;
      if (p.longitude > maxLng) maxLng = p.longitude;
    }
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(
          LatLng(minLat, minLng),
          LatLng(maxLat, maxLng),
        ),
        padding: const EdgeInsets.all(50),
      ),
    );
  }

  void _showRouteSnackBar(double distanceM, double durationSec, Parking parking) {
    final km = (distanceM / 1000).toStringAsFixed(1);
    final min = (durationSec / 60).round();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(left: 16, right: 16, bottom: 180),
        content: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ルート表示中: $km km / 約$min 分',
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () => _openGoogleMapsNav(parking.lat, parking.lng),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Google Mapsでナビ', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        duration: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> _openGoogleMapsNav(double lat, double lng) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showDetail(Parking p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ParkingDetailSheet(
        parking: p,
        onClose: () => Navigator.of(ctx).pop(),
        onNavigate: () {
          Navigator.of(ctx).pop();
          _navigateTo(p);
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition,
              initialZoom: 15,
              onPositionChanged: (_, _) => _onMapMove(),
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.parkfind.flutter',
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: _currentPosition,
                    radius: _radiusKm * 1000,
                    useRadiusInMeter: true,
                    color: AppTheme.primary.withValues(alpha: 0.15),
                    borderColor: AppTheme.primary,
                    borderStrokeWidth: 1,
                  ),
                ],
              ),
              if (_routePolyline != null && _routePolyline!.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _routePolyline!,
                      color: AppTheme.primary,
                      strokeWidth: 6,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentPosition,
                    width: 24,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        border: Border.all(color: Colors.white, width: 3),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.primary.withValues(alpha: 0.4),
                            blurRadius: 10,
                            spreadRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                  ..._parkingData.asMap().entries.map((e) {
                    final p = e.value;
                    final isMeter = p.isMeter;
                    final minPrice = _parkingData.where((x) => !x.isMeter).map((x) => x.maxPrice).fold<int>(99999, (a, b) => a < b ? a : b);
                    final isCheapest = !isMeter && p.maxPrice == minPrice;
                    final color = isMeter ? AppTheme.meterBlue : (isCheapest ? AppTheme.secondary : AppTheme.surface);
                    return Marker(
                      point: p.latLng,
                      width: 60,
                      height: 36,
                      child: GestureDetector(
                        onTap: () {
                          final idx = _parkingData.indexOf(p);
                          setState(() => _selectedCardIndex = idx);
                          _onCardTap(_filteredParking.indexOf(p), p);
                        },
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(color: Colors.white, width: 1),
                                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 1, offset: Offset(0, 1))],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(isMeter ? '路側' : '最大', style: const TextStyle(color: Colors.white, fontSize: 8)),
                                  Text(isMeter ? 'メーター' : '¥${p.maxPrice}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10)),
                                ],
                              ),
                            ),
                            CustomPaint(
                              size: const Size(8, 5),
                              painter: _TrianglePainter(color: color),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildHeader(),
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SearchArea(
                              searchController: _searchController,
                              onSearch: _executeSearch,
                              filter: _filter,
                              onFilterChanged: (f) => setState(() => _filter = f),
                              sort: _sort,
                              onSortChanged: _sortBy,
                              radiusKm: _radiusKm,
                              onRadiusChanged: _changeRadius,
                            ),
                            if (_showReSearchButton) _buildReSearchButton(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildMyLocationButton(),
                    const SizedBox(height: 8),
                  ],
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _buildResultsList(),
                ),
              ],
            ),
          ),
          if (_loading) _buildLoader(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.85),
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PhosphorIcon(PhosphorIconsFill.carProfile, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              const Text(
                'ParkFind',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: () {},
            icon: const PhosphorIcon(PhosphorIconsRegular.gear, size: 20),
            style: IconButton.styleFrom(
              foregroundColor: AppTheme.textMain,
              padding: const EdgeInsets.all(4),
              minimumSize: const Size(32, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReSearchButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: Material(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(50),
          child: InkWell(
            onTap: _searchThisArea,
            borderRadius: BorderRadius.circular(50),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(50),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PhosphorIcon(PhosphorIconsRegular.arrowsCounterClockwise, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text('このエリアで再検索', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMyLocationButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 20, bottom: 8),
        child: Material(
          color: AppTheme.surface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(25),
          elevation: 8,
          child: InkWell(
            onTap: _goToMyLocation,
            borderRadius: BorderRadius.circular(25),
            child: const SizedBox(
              width: 50,
              height: 50,
              child: Icon(PhosphorIconsFill.navigationArrow, color: AppTheme.textMain, size: 26),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsList() {
    final list = _filteredParking;
    return Container(
      height: 168,
      padding: EdgeInsets.only(left: 12, right: 12, bottom: 12 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, AppTheme.background.withValues(alpha: 0.92)],
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.hardEdge,
        itemCount: list.length,
        itemBuilder: (context, i) {
          final p = list[i];
          final globalIndex = _parkingData.indexOf(p);
          final isSelected = _selectedCardIndex == globalIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ParkingCardItem(
              parking: p,
              filteredList: list,
              isSelected: isSelected,
              onTap: () => _onCardTap(i, p),
              onNavigate: () => _navigateTo(p),
              onDetail: () => _showDetail(p),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoader() {
    return Container(
      color: AppTheme.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PhosphorIcon(PhosphorIconsFill.carProfile, color: AppTheme.primary, size: 48),
            const SizedBox(height: 24),
            const SizedBox(
              width: 50,
              height: 50,
              child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 4),
            ),
            const SizedBox(height: 16),
            Text(_loadingMessage, style: const TextStyle(color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }

}

class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    final paint = ui.Paint()..color = color;
    final path = ui.Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
