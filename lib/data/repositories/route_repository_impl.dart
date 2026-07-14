import '../../core/storage/cache_manager.dart';
import '../../domain/repositories/route_repository.dart';
import '../models/bus_operator.dart';
import '../models/bus_route.dart';
import '../models/route_metadata.dart';
import '../services/citybus_api_service.dart';
import '../services/kmb_api_service.dart';
import '../services/lwb_api_service.dart';
import '../services/transport_data_api_service.dart';

class RouteRepositoryImpl implements RouteRepository {
  RouteRepositoryImpl({
    required KmbApiService kmb,
    required LwbApiService lwb,
    required CitybusApiService citybus,
    required TransportDataApiService transportData,
    required CacheManager cache,
  }) : _kmb = kmb,
       _lwb = lwb,
       _citybus = citybus,
       _transportData = transportData,
       _cache = cache;

  static const _cacheKey = 'routes_v2';
  static const _maxAge = Duration(hours: 24);

  final KmbApiService _kmb;
  final LwbApiService _lwb;
  final CitybusApiService _citybus;
  final TransportDataApiService _transportData;
  final CacheManager _cache;
  List<BusRoute>? _memory;

  @override
  Future<List<BusRoute>> getRoutes({bool forceRefresh = false}) async {
    if (!forceRefresh && _memory != null) return _memory!;

    final cached = _cache.readList(_cacheKey);
    if (!forceRefresh && cached != null && cached.isFresh(_maxAge)) {
      return _memory = cached.data.map(BusRoute.fromJson).toList();
    }

    try {
      final results = await Future.wait<dynamic>([
        _kmb.getRoutes(),
        _citybus.getRoutes(),
        _transportData.getBusRouteMetadata(),
      ]);
      final kmbRows = results[0] as List<Map<String, dynamic>>;
      final citybusRows = results[1] as List<Map<String, dynamic>>;
      final metadata = results[2] as Map<String, RouteMetadata>;

      final combined = <BusRoute>[
        ...kmbRows.map((row) => _fromKmb(row, metadata)),
        ...citybusRows.expand((row) => _fromCitybus(row, metadata)),
      ];
      combined.sort((a, b) => a.serviceType.compareTo(b.serviceType));
      final unique = <String, BusRoute>{};
      for (final route in combined) {
        final key = [
          route.operator.code,
          route.routeNumber,
          route.bound,
          route.originTc,
          route.destinationTc,
        ].join('|');
        unique.putIfAbsent(key, () => route);
      }
      final routes = unique.values.toList();
      routes.sort(_compareRoutes);
      _memory = routes;
      await _cache.writeList(
        _cacheKey,
        routes.map((route) => route.toJson()).toList(),
      );
      return routes;
    } catch (_) {
      if (cached != null) {
        return _memory = cached.data.map(BusRoute.fromJson).toList();
      }
      rethrow;
    }
  }

  @override
  Future<List<BusRoute>> getDirections(BusRoute route) async {
    final routes = await getRoutes();
    final matches = routes
        .where(
          (item) =>
              item.operator == route.operator &&
              item.routeNumber == route.routeNumber &&
              item.serviceType == route.serviceType,
        )
        .toList();
    matches.sort((a, b) => a.bound.compareTo(b.bound));
    return matches.isEmpty ? [route] : matches;
  }

  BusRoute _fromKmb(
    Map<String, dynamic> row,
    Map<String, RouteMetadata> metadata,
  ) {
    final route = row['route']?.toString() ?? '';
    final origin = row['orig_tc']?.toString() ?? '';
    final destination = row['dest_tc']?.toString() ?? '';
    final info = _findMetadata(metadata, route, origin, destination);
    final operator = _lwb.isLongWin(info) ? BusOperator.lwb : BusOperator.kmb;
    final bound = row['bound']?.toString() ?? 'O';
    final serviceType =
        int.tryParse(row['service_type']?.toString() ?? '') ?? 1;
    return BusRoute(
      id: '${operator.code}|$route|$bound|$serviceType',
      routeNumber: route,
      operator: operator,
      bound: bound,
      serviceType: serviceType,
      originTc: origin,
      destinationTc: destination,
      fullFare: info?.fullFare,
    );
  }

  Iterable<BusRoute> _fromCitybus(
    Map<String, dynamic> row,
    Map<String, RouteMetadata> metadata,
  ) sync* {
    final route = row['route']?.toString() ?? '';
    final origin = row['orig_tc']?.toString() ?? '';
    final destination = row['dest_tc']?.toString() ?? '';
    final info = _findMetadata(metadata, route, origin, destination);
    yield BusRoute(
      id: 'CTB|$route|O|1',
      routeNumber: route,
      operator: BusOperator.citybus,
      bound: 'O',
      serviceType: 1,
      originTc: origin,
      destinationTc: destination,
      fullFare: info?.fullFare,
    );
    if (origin != destination) {
      yield BusRoute(
        id: 'CTB|$route|I|1',
        routeNumber: route,
        operator: BusOperator.citybus,
        bound: 'I',
        serviceType: 1,
        originTc: destination,
        destinationTc: origin,
        fullFare: info?.fullFare,
      );
    }
  }

  RouteMetadata? _findMetadata(
    Map<String, RouteMetadata> metadata,
    String route,
    String origin,
    String destination,
  ) {
    return metadata[RouteMetadata.key(route, origin, destination)] ??
        metadata[RouteMetadata.key(route, destination, origin)] ??
        metadata.values.cast<RouteMetadata?>().firstWhere(
          (item) => item?.routeNumber == route,
          orElse: () => null,
        );
  }

  int _compareRoutes(BusRoute a, BusRoute b) {
    final routeCompare = _naturalRouteKey(
      a.routeNumber,
    ).compareTo(_naturalRouteKey(b.routeNumber));
    if (routeCompare != 0) return routeCompare;
    final operatorCompare = a.operator.index.compareTo(b.operator.index);
    if (operatorCompare != 0) return operatorCompare;
    return a.bound.compareTo(b.bound);
  }

  String _naturalRouteKey(String route) {
    final match = RegExp(r'^(\D*)(\d+)(.*)$').firstMatch(route);
    if (match == null) return route.padLeft(12);
    final prefix = match.group(1) ?? '';
    final number = int.tryParse(match.group(2) ?? '') ?? 0;
    final suffix = match.group(3) ?? '';
    return '$prefix${number.toString().padLeft(5, '0')}$suffix';
  }
}
