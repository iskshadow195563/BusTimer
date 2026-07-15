import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/bus_route.dart';
import '../providers/view_model_providers.dart';
import '../viewmodels/home_view_model.dart';
import '../widgets/background_settings_sheet.dart';
import '../widgets/route_card.dart';
import '../widgets/status_panel.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  String? _lastOpenedPendingPath;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      appearanceViewModelProvider.select((state) => state.pendingImagePath),
      (previous, next) {
        if (next == null) {
          _lastOpenedPendingPath = null;
          return;
        }
        if (next == _lastOpenedPendingPath) return;
        _lastOpenedPendingPath = next;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.push('/background-crop');
        });
      },
    );
    ref.listen(
      appearanceViewModelProvider.select((state) => state.errorMessage),
      (previous, next) {
        if (next == null || next == previous) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(next)));
          ref.read(appearanceViewModelProvider.notifier).clearError();
        });
      },
    );
    final pendingImagePath = ref.watch(
      appearanceViewModelProvider.select((state) => state.pendingImagePath),
    );
    if (pendingImagePath != null &&
        pendingImagePath != _lastOpenedPendingPath) {
      _lastOpenedPendingPath = pendingImagePath;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.push('/background-crop');
      });
    }
    final state = ref.watch(homeViewModelProvider);
    return Scaffold(
      extendBody: true,
      body: Column(
        children: [
          _HomeHeader(
            routeCount: state.routes.length,
            onOpenAbout: () => context.push('/about'),
            onCustomizeBackground: _showBackgroundSettings,
          ),
          if (state.isOffline) const OfflineBanner(),
          Expanded(child: _buildContent(state)),
        ],
      ),
      bottomNavigationBar: _SearchBar(
        controller: _searchController,
        query: state.query,
        onChanged: ref.read(homeViewModelProvider.notifier).setQuery,
        onClear: () {
          _searchController.clear();
          ref.read(homeViewModelProvider.notifier).setQuery('');
        },
      ),
    );
  }

  Widget _buildContent(HomeState state) {
    if (state.isLoading && state.routes.isEmpty) return const LoadingCards();
    if (state.errorMessage != null && state.routes.isEmpty) {
      return StatusPanel(
        icon: state.isOffline
            ? Icons.cloud_off_rounded
            : Icons.error_outline_rounded,
        title: state.isOffline ? '目前處於離線狀態' : '未能載入路線',
        message: state.errorMessage!,
        actionLabel: '重試',
        onAction: () =>
            ref.read(homeViewModelProvider.notifier).load(forceRefresh: true),
      );
    }
    if (state.query.isNotEmpty) {
      final results = state.searchResults;
      if (results.isEmpty) {
        return const StatusPanel(
          icon: Icons.search_off_rounded,
          title: '找不到路線',
          message: '請檢查路線號碼，例如輸入 970 或 A41。',
        );
      }
      return _RouteSectionList(
        title: '搜尋結果',
        subtitle: '共 ${results.length} 個方向',
        routes: results,
        favoriteIds: state.favoriteIds,
        onOpen: _openRoute,
        onFavorite: _toggleFavorite,
      );
    }

    final favorites = state.favoriteRoutes;
    final recent = state.recentRoutes;
    if (favorites.isEmpty && recent.isEmpty) {
      return const StatusPanel(
        icon: Icons.directions_bus_filled_rounded,
        title: '搜尋你的巴士路線',
        message: '在下方輸入路線號碼，即時查找九巴、龍運及城巴路線。',
      );
    }
    return CustomScrollView(
      slivers: [
        if (favorites.isNotEmpty)
          _RouteSliverSection(
            title: '收藏路線',
            icon: Icons.star_rounded,
            routes: favorites,
            favoriteIds: state.favoriteIds,
            onOpen: _openRoute,
            onFavorite: _toggleFavorite,
          ),
        if (recent.isNotEmpty)
          _RouteSliverSection(
            title: '最近搜尋',
            icon: Icons.history_rounded,
            routes: recent,
            favoriteIds: state.favoriteIds,
            onOpen: _openRoute,
            onFavorite: _toggleFavorite,
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 130)),
      ],
    );
  }

  Future<void> _openRoute(BusRoute route) async {
    await ref.read(homeViewModelProvider.notifier).recordRecent(route);
    if (mounted) context.push('/route', extra: route);
  }

  void _toggleFavorite(BusRoute route) {
    ref.read(homeViewModelProvider.notifier).toggleFavorite(route);
  }

  void _showBackgroundSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const BackgroundSettingsSheet(),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.routeCount,
    required this.onOpenAbout,
    required this.onCustomizeBackground,
  });

  final int routeCount;
  final VoidCallback onOpenAbout;
  final VoidCallback onCustomizeBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        24,
        MediaQuery.paddingOf(context).top + 18,
        24,
        22,
      ),
      decoration: const BoxDecoration(
        color: Color(0xE000A7B5),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'BusTimer',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  routeCount == 0 ? '香港巴士實時到站時間' : '已載入 $routeCount 個路線方向',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.84)),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _HeaderAction(
                key: const ValueKey('about-button'),
                tooltip: '關於與私隱',
                icon: Icons.info_outline_rounded,
                onTap: onOpenAbout,
              ),
              const SizedBox(width: 10),
              _HeaderAction(
                key: const ValueKey('customize-background-button'),
                tooltip: '自訂背景',
                icon: Icons.wallpaper_rounded,
                onTap: onCustomizeBackground,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(icon, color: AppColors.primary, size: 26),
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.ivory.withValues(alpha: 0.88),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 24,
            offset: Offset(0, -8),
          ),
        ],
      ),
      child: TextField(
        key: const ValueKey('route-search-field'),
        controller: controller,
        onChanged: onChanged,
        textCapitalization: TextCapitalization.characters,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          hintText: '搜尋路線',
          prefixIcon: const Icon(Icons.search_rounded, size: 28),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: '清除搜尋',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                ),
        ),
      ),
    );
  }
}

class _RouteSectionList extends StatelessWidget {
  const _RouteSectionList({
    required this.title,
    required this.subtitle,
    required this.routes,
    required this.favoriteIds,
    required this.onOpen,
    required this.onFavorite,
  });

  final String title;
  final String subtitle;
  final List<BusRoute> routes;
  final Set<String> favoriteIds;
  final ValueChanged<BusRoute> onOpen;
  final ValueChanged<BusRoute> onFavorite;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
      itemCount: routes.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Row(
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                Text(subtitle, style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          );
        }
        final route = routes[index - 1];
        return RouteCard(
          route: route,
          isFavorite: favoriteIds.contains(route.storageKey),
          onTap: () => onOpen(route),
          onFavorite: () => onFavorite(route),
        );
      },
    );
  }
}

class _RouteSliverSection extends StatelessWidget {
  const _RouteSliverSection({
    required this.title,
    required this.icon,
    required this.routes,
    required this.favoriteIds,
    required this.onOpen,
    required this.onFavorite,
  });

  final String title;
  final IconData icon;
  final List<BusRoute> routes;
  final Set<String> favoriteIds;
  final ValueChanged<BusRoute> onOpen;
  final ValueChanged<BusRoute> onFavorite;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      sliver: SliverList.separated(
        itemCount: routes.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                ],
              ),
            );
          }
          final route = routes[index - 1];
          return RouteCard(
            route: route,
            isFavorite: favoriteIds.contains(route.storageKey),
            onTap: () => onOpen(route),
            onFavorite: () => onFavorite(route),
          );
        },
      ),
    );
  }
}
