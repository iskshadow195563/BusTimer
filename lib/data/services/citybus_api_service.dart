import '../../core/network/api_service.dart';

class CitybusApiService {
  CitybusApiService(this._api);

  final ApiService _api;

  Future<List<Map<String, dynamic>>> getRoutes() => _list('/route/CTB');

  Future<List<Map<String, dynamic>>> getRouteStops({
    required String route,
    required String direction,
  }) => _list('/route-stop/CTB/$route/$direction');

  Future<Map<String, dynamic>> getStop(String stopId) async {
    final json = await _api.getJson('/stop/$stopId');
    final data = json['data'];
    if (data is! Map<String, dynamic>) return const {};
    return data;
  }

  Future<List<Map<String, dynamic>>> getEta({
    required String stopId,
    required String route,
  }) => _list('/eta/CTB/$stopId/$route');

  Future<List<Map<String, dynamic>>> _list(String path) async {
    final json = await _api.getJson(path);
    final data = json['data'];
    if (data is! List<dynamic>) return const [];
    return data.cast<Map<String, dynamic>>();
  }
}
