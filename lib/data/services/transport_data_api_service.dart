import 'package:flutter/foundation.dart';
import 'package:xml/xml.dart';

import '../../core/network/api_service.dart';
import '../models/route_metadata.dart';

class TransportDataApiService {
  TransportDataApiService(this._api);

  final ApiService _api;

  Future<Map<String, RouteMetadata>> getBusRouteMetadata() async {
    final xml = await _api.getText('/ROUTE_BUS.xml');
    final records = await compute(_parseRouteMetadata, xml);
    return {for (final record in records) record.matchKey: record};
  }
}

List<RouteMetadata> _parseRouteMetadata(String source) {
  final document = XmlDocument.parse(source);
  return document
      .findAllElements('ROUTE')
      .map((element) {
        String text(String name) =>
            element.getElement(name)?.innerText.trim() ?? '';
        return RouteMetadata(
          routeNumber: text('ROUTE_NAMEC'),
          companyCode: text('COMPANY_CODE'),
          originTc: text('LOC_START_NAMEC'),
          destinationTc: text('LOC_END_NAMEC'),
          fullFare: double.tryParse(text('FULL_FARE')),
        );
      })
      .toList(growable: false);
}
