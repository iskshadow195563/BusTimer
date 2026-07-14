import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/eta_formatter.dart';
import '../../data/models/bus_stop.dart';
import '../../data/models/eta_record.dart';

class StopCard extends StatelessWidget {
  const StopCard({
    required this.stop,
    required this.expanded,
    required this.eta,
    required this.isEtaLoading,
    required this.isEtaRetrying,
    required this.noEtaAvailable,
    required this.isNearest,
    required this.distanceMeters,
    required this.onTap,
    super.key,
  });

  final BusStop stop;
  final bool expanded;
  final List<EtaRecord> eta;
  final bool isEtaLoading;
  final bool isEtaRetrying;
  final bool noEtaAvailable;
  final bool isNearest;
  final double? distanceMeters;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fare = stop.fareToTerminus == null
        ? '--'
        : '\$${stop.fareToTerminus!.toStringAsFixed(1)}';
    return Card(
      color: expanded
          ? AppColors.aqua.withValues(alpha: 0.72)
          : Colors.white.withValues(alpha: 0.72),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(26),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: expanded ? AppColors.primary : AppColors.mint,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      '${stop.sequence}',
                      style: TextStyle(
                        color: expanded ? Colors.white : AppColors.muted,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stop.nameTc,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '站號 ${stop.id}  ·  車費 $fare',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                        if (isNearest) ...[
                          const SizedBox(height: 7),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '距離最近 · ${_formatDistance(distanceMeters)}',
                              style: const TextStyle(
                                color: AppColors.primaryDark,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: expanded
                ? EtaPanel(
                    eta: eta,
                    isLoading: isEtaLoading,
                    isRetrying: isEtaRetrying,
                    noEtaAvailable: noEtaAvailable,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  String _formatDistance(double? meters) {
    if (meters == null) return '距離計算中';
    if (meters < 1000) return '約 ${meters.round()} 米';
    return '約 ${(meters / 1000).toStringAsFixed(1)} 公里';
  }
}

class EtaPanel extends StatelessWidget {
  const EtaPanel({
    required this.eta,
    required this.isLoading,
    required this.isRetrying,
    required this.noEtaAvailable,
    super.key,
  });

  final List<EtaRecord> eta;
  final bool isLoading;
  final bool isRetrying;
  final bool noEtaAvailable;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white),
      ),
      child: Column(
        children: [
          if (isLoading)
            const LinearProgressIndicator(
              minHeight: 2,
              color: AppColors.primary,
              backgroundColor: AppColors.aqua,
            ),
          if (eta.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: isLoading ? 13 : 0),
              child: _EtaStatus(
                isLoading: isLoading,
                isRetrying: isRetrying,
                noEtaAvailable: noEtaAvailable,
              ),
            )
          else
            for (var index = 0; index < eta.length && index < 3; index++) ...[
              if (index > 0) const Divider(height: 18, color: AppColors.line),
              _EtaRow(index: index, record: eta[index]),
            ],
        ],
      ),
    );
  }
}

class _EtaStatus extends StatelessWidget {
  const _EtaStatus({
    required this.isLoading,
    required this.isRetrying,
    required this.noEtaAvailable,
  });

  final bool isLoading;
  final bool isRetrying;
  final bool noEtaAvailable;

  @override
  Widget build(BuildContext context) {
    final (icon, title, detail) = switch ((
      isLoading,
      isRetrying,
      noEtaAvailable,
    )) {
      (true, true, _) => (
        Icons.sync_rounded,
        '正在再次向官方刷新',
        '首次回應沒有可識別的有效時間，現正自動重試一次。',
      ),
      (true, false, _) => (
        Icons.cloud_download_outlined,
        '正在讀取官方到站時間',
        'ETA 不使用快取，請稍候。',
      ),
      (_, _, true) => (
        Icons.schedule_outlined,
        '官方暫未提供到站時間',
        'BusTimer 已自動重新載入一次；為確保準確，不會估算或偽造班次。',
      ),
      _ => (
        Icons.error_outline_rounded,
        '未能取得官方到站時間',
        '請使用上方重試，BusTimer 不會以橫杠或估算時間代替。',
      ),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryDark),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                detail,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EtaRow extends StatelessWidget {
  const _EtaRow({required this.index, required this.record});

  final int index;
  final EtaRecord record;

  @override
  Widget build(BuildContext context) {
    const labels = ['第一班', '第二班', '第三班'];
    final value = formatEta(record.eta);
    return Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(
            labels[index],
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: Text(
              value,
              key: ValueKey(value),
              style: TextStyle(
                color: value == '即將到站' ? AppColors.primaryDark : AppColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        if (record.remarkTc.isNotEmpty)
          Flexible(
            child: Text(
              record.remarkTc,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
