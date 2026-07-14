import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/error/api_exception.dart';
import '../../core/location/location_service.dart';
import '../../core/location/nearest_stop_finder.dart';
import '../../data/models/bus_route.dart';
import '../../data/models/bus_stop.dart';
import '../../data/models/eta_record.dart';
import '../../domain/repositories/bus_repository.dart';

class RouteDetailState {
  const RouteDetailState({
    this.stops = const [],
    this.selectedStopId,
    this.nearestStopId,
    this.nearestStopDistanceMeters,
    this.eta = const [],
    this.isLoading = true,
    this.isEtaLoading = false,
    this.isEtaRetrying = false,
    this.isLocating = false,
    this.noEtaAvailable = false,
    this.isOffline = false,
    this.errorMessage,
    this.locationMessage,
    this.locationFailureType,
    this.lastUpdated,
  });

  final List<BusStop> stops;
  final String? selectedStopId;
  final String? nearestStopId;
  final double? nearestStopDistanceMeters;
  final List<EtaRecord> eta;
  final bool isLoading;
  final bool isEtaLoading;
  final bool isEtaRetrying;
  final bool isLocating;
  final bool noEtaAvailable;
  final bool isOffline;
  final String? errorMessage;
  final String? locationMessage;
  final LocationFailureType? locationFailureType;
  final DateTime? lastUpdated;

  RouteDetailState copyWith({
    List<BusStop>? stops,
    String? selectedStopId,
    String? nearestStopId,
    double? nearestStopDistanceMeters,
    List<EtaRecord>? eta,
    bool? isLoading,
    bool? isEtaLoading,
    bool? isEtaRetrying,
    bool? isLocating,
    bool? noEtaAvailable,
    bool? isOffline,
    String? errorMessage,
    String? locationMessage,
    LocationFailureType? locationFailureType,
    DateTime? lastUpdated,
    bool clearError = false,
    bool clearLocationMessage = false,
    bool clearLocationFailure = false,
    bool clearNearestStop = false,
  }) {
    return RouteDetailState(
      stops: stops ?? this.stops,
      selectedStopId: selectedStopId ?? this.selectedStopId,
      nearestStopId: clearNearestStop
          ? null
          : nearestStopId ?? this.nearestStopId,
      nearestStopDistanceMeters: clearNearestStop
          ? null
          : nearestStopDistanceMeters ?? this.nearestStopDistanceMeters,
      eta: eta ?? this.eta,
      isLoading: isLoading ?? this.isLoading,
      isEtaLoading: isEtaLoading ?? this.isEtaLoading,
      isEtaRetrying: isEtaRetrying ?? this.isEtaRetrying,
      isLocating: isLocating ?? this.isLocating,
      noEtaAvailable: noEtaAvailable ?? this.noEtaAvailable,
      isOffline: isOffline ?? this.isOffline,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      locationMessage: clearLocationMessage
          ? null
          : locationMessage ?? this.locationMessage,
      locationFailureType: clearLocationFailure
          ? null
          : locationFailureType ?? this.locationFailureType,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class RouteDetailViewModel extends StateNotifier<RouteDetailState> {
  RouteDetailViewModel({
    required BusRepository repository,
    required LocationService locationService,
    required this.route,
  }) : _repository = repository,
       _locationService = locationService,
       super(const RouteDetailState()) {
    load();
  }

  final BusRepository _repository;
  final LocationService _locationService;
  final BusRoute route;
  int _etaRequestVersion = 0;

  Future<void> load({bool forceRefresh = false}) async {
    _etaRequestVersion++;
    state = state.copyWith(
      isLoading: true,
      isEtaLoading: false,
      isEtaRetrying: false,
      noEtaAvailable: false,
      clearError: true,
    );
    try {
      final stops = await _repository.getStops(
        route,
        forceRefresh: forceRefresh,
      );
      if (stops.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          isLocating: false,
          stops: const [],
        );
        return;
      }
      state = state.copyWith(
        stops: stops,
        selectedStopId: '__none__',
        isLoading: false,
        clearError: true,
      );
      await locateNearestStop(fallbackToFirstStop: true);
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        isLocating: false,
        isOffline: error.isOffline,
        errorMessage: error.message,
      );
    } on Object {
      state = state.copyWith(
        isLoading: false,
        isLocating: false,
        errorMessage: '未能載入車站資料',
      );
    }
  }

  Future<void> locateNearestStop({bool fallbackToFirstStop = false}) async {
    if (state.stops.isEmpty || state.isLocating) return;
    state = state.copyWith(
      isLocating: true,
      locationMessage: '正在讀取 GPS 並尋找最近車站…',
      clearLocationFailure: true,
      clearNearestStop: true,
    );
    try {
      final location = await _locationService.getCurrentLocation();
      final nearest = findNearestStop(state.stops, location);
      if (nearest == null) {
        throw const LocationFailure(
          LocationFailureType.unavailable,
          '官方車站暫時沒有有效座標，未能判斷最近車站。',
        );
      }
      _etaRequestVersion++;
      state = state.copyWith(
        selectedStopId: nearest.stop.id,
        nearestStopId: nearest.stop.id,
        nearestStopDistanceMeters: nearest.distanceMeters,
        eta: const [],
        isEtaLoading: false,
        isEtaRetrying: false,
        isLocating: false,
        noEtaAvailable: false,
        locationMessage:
            '已按目前位置自動展開最近車站（定位誤差約 ${location.accuracyMeters.ceil()} 米）',
        clearLocationFailure: true,
      );
      await refreshEta();
    } on LocationFailure catch (error) {
      final needsFallback =
          fallbackToFirstStop && state.selectedStopId == '__none__';
      if (needsFallback) _etaRequestVersion++;
      state = state.copyWith(
        selectedStopId: needsFallback ? state.stops.first.id : null,
        isLocating: false,
        locationMessage: error.message,
        locationFailureType: error.type,
      );
      if (needsFallback) await refreshEta();
    } on Object {
      final needsFallback =
          fallbackToFirstStop && state.selectedStopId == '__none__';
      if (needsFallback) _etaRequestVersion++;
      state = state.copyWith(
        selectedStopId: needsFallback ? state.stops.first.id : null,
        isLocating: false,
        locationMessage: '目前未能讀取裝置位置，請稍後再定位。',
        locationFailureType: LocationFailureType.unavailable,
      );
      if (needsFallback) await refreshEta();
    }
  }

  Future<void> handleLocationAction() async {
    final failure = state.locationFailureType;
    if (failure == LocationFailureType.serviceDisabled ||
        failure == LocationFailureType.permissionDeniedForever) {
      await _locationService.openRelevantSettings(failure!);
      return;
    }
    await locateNearestStop();
  }

  Future<void> selectStop(BusStop stop) async {
    _etaRequestVersion++;
    if (state.selectedStopId == stop.id) {
      state = state.copyWith(
        selectedStopId: '__none__',
        eta: const [],
        isEtaLoading: false,
        isEtaRetrying: false,
        noEtaAvailable: false,
      );
      return;
    }
    state = state.copyWith(
      selectedStopId: stop.id,
      eta: const [],
      isEtaLoading: false,
      isEtaRetrying: false,
      noEtaAvailable: false,
      clearError: true,
    );
    await refreshEta();
  }

  Future<void> refreshEta() async {
    if (state.isEtaLoading || state.selectedStopId == null) return;
    final stop = state.stops.cast<BusStop?>().firstWhere(
      (item) => item?.id == state.selectedStopId,
      orElse: () => null,
    );
    if (stop == null) return;

    final requestVersion = ++_etaRequestVersion;
    state = state.copyWith(
      isEtaLoading: true,
      isEtaRetrying: false,
      noEtaAvailable: false,
      clearError: true,
    );
    try {
      var eta = _validEta(await _repository.getEta(route, stop));
      if (!_isCurrentRequest(requestVersion, stop.id)) return;

      if (eta.isEmpty) {
        state = state.copyWith(isEtaRetrying: true);
        eta = _validEta(await _repository.getEta(route, stop));
        if (!_isCurrentRequest(requestVersion, stop.id)) return;
      }

      final changed = !listEquals(state.eta, eta);
      state = state.copyWith(
        eta: changed ? eta : state.eta,
        isEtaLoading: false,
        isEtaRetrying: false,
        noEtaAvailable: eta.isEmpty,
        isOffline: false,
        lastUpdated: DateTime.now(),
        clearError: true,
      );
    } on ApiException catch (error) {
      if (!_isCurrentRequest(requestVersion, stop.id)) return;
      state = state.copyWith(
        isEtaLoading: false,
        isEtaRetrying: false,
        isOffline: error.isOffline,
        errorMessage: error.message,
      );
    } on Object {
      if (!_isCurrentRequest(requestVersion, stop.id)) return;
      state = state.copyWith(
        isEtaLoading: false,
        isEtaRetrying: false,
        errorMessage: '未能更新到站時間',
      );
    }
  }

  List<EtaRecord> _validEta(List<EtaRecord> records) {
    final oldestAccepted = DateTime.now().subtract(const Duration(minutes: 1));
    return records
        .where((record) {
          final eta = record.eta;
          return eta != null && !eta.isBefore(oldestAccepted);
        })
        .take(3)
        .toList(growable: false);
  }

  bool _isCurrentRequest(int requestVersion, String stopId) =>
      requestVersion == _etaRequestVersion && state.selectedStopId == stopId;
}
