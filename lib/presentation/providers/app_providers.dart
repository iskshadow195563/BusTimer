import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

import '../../core/location/location_service.dart';
import '../../core/network/api_service.dart';
import '../../core/network/network_info.dart';
import '../../core/storage/cache_manager.dart';
import '../../core/storage/local_preferences.dart';
import '../../data/repositories/appearance_repository_impl.dart';
import '../../data/repositories/bus_repository_impl.dart';
import '../../data/repositories/eta_repository_impl.dart';
import '../../data/repositories/route_repository_impl.dart';
import '../../data/repositories/stop_repository_impl.dart';
import '../../data/services/citybus_api_service.dart';
import '../../data/services/background_image_service.dart';
import '../../data/services/kmb_api_service.dart';
import '../../data/services/lwb_api_service.dart';
import '../../data/services/transport_data_api_service.dart';
import '../../domain/repositories/bus_repository.dart';
import '../../domain/repositories/appearance_repository.dart';

final cacheManagerProvider = Provider<CacheManager>(
  (ref) => CacheManager(Hive.box<String>('bustimer_cache')),
);

final localPreferencesProvider = Provider<LocalPreferences>(
  (ref) => LocalPreferences(),
);

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfo(Connectivity()),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => const GeolocatorLocationService(),
);

final backgroundImageServiceProvider = Provider<BackgroundImageService>(
  (ref) => BackgroundImageService(),
);

final appearanceRepositoryProvider = Provider<AppearanceRepository>(
  (ref) => AppearanceRepositoryImpl(
    imageService: ref.watch(backgroundImageServiceProvider),
  ),
);

final kmbApiServiceProvider = Provider<KmbApiService>(
  (ref) => KmbApiService(
    ApiService(baseUrl: 'https://data.etabus.gov.hk/v1/transport/kmb'),
  ),
);

final lwbApiServiceProvider = Provider<LwbApiService>(
  (ref) => const LwbApiService(),
);

final citybusApiServiceProvider = Provider<CitybusApiService>(
  (ref) => CitybusApiService(
    ApiService(baseUrl: 'https://rt.data.gov.hk/v2/transport/citybus'),
  ),
);

final transportDataApiServiceProvider = Provider<TransportDataApiService>(
  (ref) => TransportDataApiService(
    ApiService(baseUrl: 'https://static.data.gov.hk/td/routes-fares-xml'),
  ),
);

final busRepositoryProvider = Provider<BusRepository>((ref) {
  final routeRepository = RouteRepositoryImpl(
    kmb: ref.watch(kmbApiServiceProvider),
    lwb: ref.watch(lwbApiServiceProvider),
    citybus: ref.watch(citybusApiServiceProvider),
    transportData: ref.watch(transportDataApiServiceProvider),
    cache: ref.watch(cacheManagerProvider),
  );
  final stopRepository = StopRepositoryImpl(
    kmb: ref.watch(kmbApiServiceProvider),
    citybus: ref.watch(citybusApiServiceProvider),
    cache: ref.watch(cacheManagerProvider),
  );
  final etaRepository = EtaRepositoryImpl(
    kmb: ref.watch(kmbApiServiceProvider),
    citybus: ref.watch(citybusApiServiceProvider),
  );
  return BusRepositoryImpl(
    routes: routeRepository,
    stops: stopRepository,
    eta: etaRepository,
  );
});
