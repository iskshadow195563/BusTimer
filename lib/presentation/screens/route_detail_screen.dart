import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/location/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/bus_route.dart';
import '../../data/models/bus_stop.dart';
import '../providers/view_model_providers.dart';
import '../widgets/route_schematic_card.dart';
import '../widgets/status_panel.dart';
import '../widgets/stop_card.dart';

class RouteDetailScreen extends ConsumerStatefulWidget {
  const RouteDetailScreen({required this.route, super.key});

  final BusRoute route;

  @override
  ConsumerState<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends ConsumerState<RouteDetailScreen> {
  late BusRoute _selectedRoute = widget.route;
  bool _slideFromRight = true;

  @override
  Widget build(BuildContext context) {
    final directions = ref
        .watch(routeDirectionsProvider(widget.route))
        .when(
          data: (value) => value,
          loading: () => [widget.route],
          error: (_, _) => [widget.route],
        );
    final favorite = ref.watch(
      homeViewModelProvider.select(
        (state) => state.favoriteIds.contains(_selectedRoute.storageKey),
      ),
    );
    final refresh = ref.watch(
      routeDetailViewModelProvider(_selectedRoute).select(
        (state) => (loading: state.isEtaLoading, updated: state.lastUpdated),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_selectedRoute.operator.displayName} - ${_selectedRoute.routeNumber}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            Text(
              refresh.updated == null ? '正在取得實時資料' : '每 10 秒自動更新',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
          ],
        ),
        actions: [
          IconButton.filledTonal(
            tooltip: favorite ? '取消收藏' : '加入收藏',
            onPressed: () => ref
                .read(homeViewModelProvider.notifier)
                .toggleFavorite(_selectedRoute),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.94),
              foregroundColor: AppColors.accent,
            ),
            icon: Icon(
              favorite ? Icons.star_rounded : Icons.star_border_rounded,
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: '自動更新狀態',
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(16),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: refresh.loading
                    ? const SizedBox(
                        key: ValueKey('refreshing'),
                        width: 21,
                        height: 21,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      )
                    : const Icon(
                        Icons.cloud_done_rounded,
                        key: ValueKey('updated'),
                        color: AppColors.primary,
                      ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: [
                  for (final route in directions)
                    ButtonSegment<String>(
                      value: route.id,
                      label: Text(
                        '往 ${route.destinationTc}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
                selected: {_selectedRoute.id},
                onSelectionChanged: (selection) {
                  final next = directions.firstWhere(
                    (route) => route.id == selection.first,
                  );
                  final oldIndex = directions.indexWhere(
                    (route) => route.id == _selectedRoute.id,
                  );
                  final nextIndex = directions.indexOf(next);
                  setState(() {
                    _slideFromRight = nextIndex > oldIndex;
                    _selectedRoute = next;
                  });
                },
                showSelectedIcon: false,
                style: ButtonStyle(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  ),
                  backgroundColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected)
                        ? AppColors.aqua
                        : Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final begin = Offset(_slideFromRight ? 0.16 : -0.16, 0);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: begin,
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: RouteDirectionContent(
                key: ValueKey(_selectedRoute.id),
                route: _selectedRoute,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RouteDirectionContent extends ConsumerStatefulWidget {
  const RouteDirectionContent({required this.route, super.key});

  final BusRoute route;

  @override
  ConsumerState<RouteDirectionContent> createState() =>
      _RouteDirectionContentState();
}

class _RouteDirectionContentState extends ConsumerState<RouteDirectionContent>
    with WidgetsBindingObserver {
  Timer? _timer;
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _stopKeys = {};
  String? _lastAutoScrolledStopId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(etaRefreshInterval, (_) {
      ref
          .read(routeDetailViewModelProvider(widget.route).notifier)
          .refreshEta();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref
          .read(routeDetailViewModelProvider(widget.route).notifier)
          .refreshEta();
      _startTimer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _timer?.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _scrollToNearestStop(String stopId) async {
    if (!mounted || _lastAutoScrolledStopId == stopId) return;
    _lastAutoScrolledStopId = stopId;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_scrollController.hasClients) return;

    final state = ref.read(routeDetailViewModelProvider(widget.route));
    final stopIndex = state.stops.indexWhere((stop) => stop.id == stopId);
    if (stopIndex < 0) return;
    final estimatedOffset = 190.0 + stopIndex * 106.0;
    await _scrollController.animateTo(
      estimatedOffset.clamp(0, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
    await WidgetsBinding.instance.endOfFrame;
    final stopContext = _stopKeys[stopId]?.currentContext;
    if (stopContext != null && stopContext.mounted) {
      await Scrollable.ensureVisible(
        stopContext,
        alignment: 0.1,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = routeDetailViewModelProvider(widget.route);
    ref.listen(provider.select((state) => state.nearestStopId), (_, next) {
      if (next == null) {
        _lastAutoScrolledStopId = null;
      } else {
        _scrollToNearestStop(next);
      }
    });
    final base = ref.watch(
      provider.select(
        (state) => (
          stops: state.stops,
          selectedStopId: state.selectedStopId,
          nearestStopId: state.nearestStopId,
          nearestStopDistanceMeters: state.nearestStopDistanceMeters,
          isLoading: state.isLoading,
          isLocating: state.isLocating,
          locationMessage: state.locationMessage,
          locationFailureType: state.locationFailureType,
          isOffline: state.isOffline,
          errorMessage: state.errorMessage,
        ),
      ),
    );
    if (base.isLoading && base.stops.isEmpty) {
      return const LoadingCards(count: 4);
    }
    if (base.errorMessage != null && base.stops.isEmpty) {
      return StatusPanel(
        icon: base.isOffline
            ? Icons.cloud_off_rounded
            : Icons.error_outline_rounded,
        title: base.isOffline ? '目前沒有網絡連線' : '未能載入車站',
        message: base.errorMessage!,
        actionLabel: '重試',
        onAction: () => ref
            .read(routeDetailViewModelProvider(widget.route).notifier)
            .load(forceRefresh: true),
      );
    }
    if (base.stops.isEmpty) {
      return const StatusPanel(
        icon: Icons.signpost_outlined,
        title: '沒有車站資料',
        message: '官方資料暫時沒有提供此路線方向的車站。',
      );
    }
    final headerCount = base.errorMessage == null ? 2 : 3;
    return ListView.separated(
      key: PageStorageKey(widget.route.id),
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 32),
      itemCount: base.stops.length + headerCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return RouteSchematicCard(
            route: widget.route,
            stops: base.stops,
            selectedStopId: base.selectedStopId,
          );
        }
        if (index == 1) {
          return _LocationPanel(
            isLocating: base.isLocating,
            message: base.locationMessage,
            failureType: base.locationFailureType,
            onAction: () => ref.read(provider.notifier).handleLocationAction(),
          );
        }
        if (base.errorMessage != null && index == 2) {
          return _InlineError(
            message: base.errorMessage!,
            onRetry: () => ref.read(provider.notifier).refreshEta(),
          );
        }
        final stopIndex = index - headerCount;
        final stop = base.stops[stopIndex];
        return _StopItem(
          key: _stopKeys.putIfAbsent(stop.id, GlobalKey.new),
          route: widget.route,
          stop: stop,
        );
      },
    );
  }
}

class _StopItem extends ConsumerWidget {
  const _StopItem({required this.route, required this.stop, super.key});

  final BusRoute route;
  final BusStop stop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = routeDetailViewModelProvider(route);
    final expanded = ref.watch(
      provider.select((state) => state.selectedStopId == stop.id),
    );
    final panel = expanded
        ? ref.watch(
            provider.select(
              (state) => (
                eta: state.eta,
                showLoading: state.eta.isEmpty && state.isEtaLoading,
                showRetrying: state.eta.isEmpty && state.isEtaRetrying,
                noEtaAvailable: state.noEtaAvailable,
              ),
            ),
          )
        : (
            eta: const <dynamic>[],
            showLoading: false,
            showRetrying: false,
            noEtaAvailable: false,
          );
    final nearest = ref.watch(
      provider.select(
        (state) => (
          isNearest: state.nearestStopId == stop.id,
          distance: state.nearestStopId == stop.id
              ? state.nearestStopDistanceMeters
              : null,
        ),
      ),
    );
    return StopCard(
      stop: stop,
      expanded: expanded,
      eta: panel.eta.cast(),
      isEtaLoading: panel.showLoading,
      isEtaRetrying: panel.showRetrying,
      noEtaAvailable: panel.noEtaAvailable,
      isNearest: nearest.isNearest,
      distanceMeters: nearest.distance,
      onTap: () => ref.read(provider.notifier).selectStop(stop),
    );
  }
}

class _LocationPanel extends StatelessWidget {
  const _LocationPanel({
    required this.isLocating,
    required this.message,
    required this.failureType,
    required this.onAction,
  });

  final bool isLocating;
  final String? message;
  final LocationFailureType? failureType;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final opensSettings =
        failureType == LocationFailureType.serviceDisabled ||
        failureType == LocationFailureType.permissionDeniedForever;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          if (isLocating)
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            )
          else
            Icon(
              failureType == null
                  ? Icons.my_location_rounded
                  : Icons.location_off_rounded,
              color: failureType == null
                  ? AppColors.primary
                  : AppColors.primaryDark,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message ?? '準備讀取 GPS 並自動展開最近車站',
              style: const TextStyle(fontSize: 13, height: 1.35),
            ),
          ),
          if (!isLocating)
            TextButton(
              onPressed: onAction,
              child: Text(opensSettings ? '開啟設定' : '重新定位'),
            ),
        ],
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warningContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: AppColors.primaryDark),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
          TextButton(onPressed: onRetry, child: const Text('重試')),
        ],
      ),
    );
  }
}
