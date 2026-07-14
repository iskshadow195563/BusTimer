import '../../core/storage/cache_manager.dart';
import '../../domain/repositories/stop_repository.dart';
import '../models/bus_operator.dart';
import '../models/bus_route.dart';
import '../models/bus_stop.dart';
import '../services/citybus_api_service.dart';
import '../services/kmb_api_service.dart';

class StopRepositoryImpl implements StopRepository {
  StopRepositoryImpl({
    required KmbApiService kmb,
    required CitybusApiService citybus,
    required CacheManager cache,
  }) : _kmb = kmb,
       _citybus = citybus,
       _cache = cache;

  static const _maxAge = Duration(hours: 24);
  final KmbApiService _kmb;
  final CitybusApiService _citybus;
  final CacheManager _cache;
  Map<String, Map<String, dynamic>>? _kmbStopIndex;

  @override
  Future<List<BusStop>> getStops(
    BusRoute route, {
    bool forceRefresh = false,
  }) async {
    final key = 'stops_${route.id}';
    final cached = _cache.readList(key);
    if (!forceRefresh && cached != null && cached.isFresh(_maxAge)) {
      return cached.data.map(BusStop.fromJson).toList();
    }
    try {
      final stops = route.operator == BusOperator.citybus
          ? await _getCitybusStops(route)
          : await _getKmbStops(route);
      await _cache.writeList(key, stops.map((stop) => stop.toJson()).toList());
      return stops;
    } catch (_) {
      if (cached != null) return cached.data.map(BusStop.fromJson).toList();
      rethrow;
    }
  }

  Future<List<BusStop>> _getKmbStops(BusRoute route) async {
    final direction = route.bound == 'I' ? 'inbound' : 'outbound';
    final futures = <Future<dynamic>>[
      _kmb.getRouteStops(
        route: route.routeNumber,
        direction: direction,
        serviceType: route.serviceType,
      ),
      if (_kmbStopIndex == null) _kmb.getStops(),
    ];
    final results = await Future.wait(futures);
    final routeStops = results.first as List<Map<String, dynamic>>;
    if (_kmbStopIndex == null) {
      final rows = results[1] as List<Map<String, dynamic>>;
      _kmbStopIndex = {for (final row in rows) '${row['stop']}': row};
    }
    return routeStops.map((row) {
      final id = row['stop']?.toString() ?? '';
      final info = _kmbStopIndex![id] ?? const <String, dynamic>{};
      final sequence = int.tryParse(row['seq']?.toString() ?? '') ?? 0;
      return BusStop(
        id: id,
        nameTc: info['name_tc']?.toString() ?? '未命名車站',
        sequence: sequence,
        latitude: double.tryParse(info['lat']?.toString() ?? '') ?? 0,
        longitude: double.tryParse(info['long']?.toString() ?? '') ?? 0,
        fareToTerminus: sequence == 1 ? route.fullFare : null,
      );
    }).toList();
  }

  Future<List<BusStop>> _getCitybusStops(BusRoute route) async {
    final direction = route.bound == 'I' ? 'inbound' : 'outbound';
    final routeStops = await _citybus.getRouteStops(
      route: route.routeNumber,
      direction: direction,
    );
    final result = <BusStop>[];
    for (var offset = 0; offset < routeStops.length; offset += 6) {
      final chunk = routeStops.skip(offset).take(6).toList();
      final stopRows = await Future.wait(
        chunk.map((row) => _citybus.getStop(row['stop']?.toString() ?? '')),
      );
      for (var index = 0; index < chunk.length; index++) {
        final routeRow = chunk[index];
        final info = stopRows[index];
        final sequence = int.tryParse(routeRow['seq']?.toString() ?? '') ?? 0;
        result.add(
          BusStop(
            id: routeRow['stop']?.toString() ?? '',
            nameTc: info['name_tc']?.toString() ?? '未命名車站',
            sequence: sequence,
            latitude: double.tryParse(info['lat']?.toString() ?? '') ?? 0,
            longitude: double.tryParse(info['long']?.toString() ?? '') ?? 0,
            fareToTerminus: sequence == 1 ? route.fullFare : null,
          ),
        );
      }
    }
    return result;
  }
}
