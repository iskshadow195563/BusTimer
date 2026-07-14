import '../models/route_metadata.dart';

/// 龍運與九巴共用運輸署 ETA 端點；此服務負責從運輸署路線資料辨認龍運。
class LwbApiService {
  const LwbApiService();

  bool isLongWin(RouteMetadata? metadata) =>
      metadata?.companyCode.split('+').contains('LWB') ?? false;
}
