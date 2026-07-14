String formatEta(DateTime? eta, {DateTime? now}) {
  if (eta == null) return '官方暫未提供';
  final difference = eta.difference(now ?? DateTime.now());
  if (difference.inSeconds < -60) return '官方時間已失效';
  if (difference.inSeconds <= 60) return '即將到站';
  final minutes = (difference.inSeconds / 60).ceil();
  return '$minutes 分鐘';
}
