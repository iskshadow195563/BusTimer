# BusTimer v1.1.0

這個版本已準備用於 Google Play 內部測試及正式審核。

## 主要功能

- 支援九巴、龍運及城巴公開路線、車站與實時到站資料
- 每 10 秒更新目前展開車站的官方 ETA
- 以 GPS 計算所選路線中距離最近的車站並自動展開
- 支援收藏、最近搜尋及本機自訂背景
- 新增完整「關於與私隱」頁、公開資料來源及非官方聲明
- 新增 BusTimer launcher 圖示、Google Play 圖示、feature graphic 及四張實機截圖

## Android 發佈資料

- Package ID：`hk.bustimer.bustimer`
- Version name：`1.1.0`
- Version code：`3`
- Min SDK：24
- Target SDK：36
- 發佈檔：`BusTimer-v1.1.0-android.aab`
- SHA-256：`561bd89bc4e9e93a0f8fa03553d126f676d1a4a3ae6c2c62e76465f3f7738c53`

## 驗證結果

- `flutter analyze`：通過
- `flutter test`：29 項全部通過
- Bundletool 1.18.3：AAB 驗證通過
- APK Signature Scheme v2：簽名驗證通過
- Android API 35 模擬器：冷啟動、路線搜尋、城巴 970 三班 ETA、GPS 最近站、關於私隱頁及 launcher 圖示驗證通過

> AAB 是供 Google Play Console 上載的發佈檔，不能像 APK 一樣直接在手機開啟安裝。正式分發會由 Play App Signing 重新簽署裝置 APK。
