import '../../core/network/api_service.dart';

class KmbApiService {
  KmbApiService(this._api);

  final ApiService _api;

  Future<List<Map<String, dynamic>>> getRoutes() => _list('/route/');

  Future<List<Map<String, dynamic>>> getStops() => _list('/stop');

  Future<List<Map<String, dynamic>>> getRouteStops({
    required String route,
    required String direction,
    required int serviceType,
  }) => _list('/route-stop/$route/$direction/$serviceType');

  Future<List<Map<String, dynamic>>> getRouteEta({
    required String route,
    required int serviceType,
  }) => _list('/route-eta/$route/$serviceType');

  Future<List<Map<String, dynamic>>> _list(String path) async {
    final json = await _api.getJson(path);
    final data = json['data'];
    if (data is! List<dynamic>) return const [];
    return data.cast<Map<String, dynamic>>();
  }
}
