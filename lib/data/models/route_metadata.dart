class RouteMetadata {
  const RouteMetadata({
    required this.routeNumber,
    required this.companyCode,
    required this.originTc,
    required this.destinationTc,
    required this.fullFare,
  });

  final String routeNumber;
  final String companyCode;
  final String originTc;
  final String destinationTc;
  final double? fullFare;

  String get matchKey =>
      '${routeNumber.toUpperCase()}|${_normalize(originTc)}|${_normalize(destinationTc)}';

  static String key(String route, String origin, String destination) =>
      '${route.toUpperCase()}|${_normalize(origin)}|${_normalize(destination)}';

  static String _normalize(String value) =>
      value.replaceAll(RegExp(r'[\s()（）\-]'), '').toUpperCase();
}
