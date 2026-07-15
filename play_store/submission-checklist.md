# BusTimer Google Play 上架清單

## 應用程式設定

- [ ] 在 Play Console 建立應用程式，預設語言選擇繁體中文（香港）
- [ ] 應用程式名稱填寫 `BusTimer`
- [ ] 選擇「應用程式」、「免費」及「旅遊與地方資訊」
- [ ] 確認 package ID 為 `hk.bustimer.bustimer`
- [ ] 啟用 Play App Signing，保存 Play 產生的 app signing certificate 資料

## 商店資訊

- [ ] 貼上 `listing-zh-HK.md` 的簡短及完整說明
- [ ] 上載 `graphics/app-icon-512x512.png`
- [ ] 上載 `graphics/feature-graphic-1024x500.png`
- [ ] 上載 `screenshots/` 內至少兩張手機截圖
- [ ] 聯絡電郵填寫 `iskshadow195563@gmail.com`
- [ ] 私隱政策填寫 `https://iskshadow195563.github.io/BusTimer/privacy/`

## 應用程式內容

- [ ] 廣告：否
- [ ] 應用程式存取權：所有功能無需登入
- [ ] 資料安全：按 `data-safety.md` 及實際版本填寫
- [ ] 目標對象及內容：一般公共交通乘客，不以兒童為主要對象
- [ ] 內容分級問卷：按實際功能完成
- [ ] 政府應用程式聲明：選擇非政府應用程式；確認非官方聲明及資料來源清晰可見

## 測試及發佈

- [ ] 建立內部測試版本並上載已簽署 AAB
- [ ] 安裝 Play 產生的測試版本，驗證搜尋、定位、ETA、收藏、背景及私隱頁
- [ ] 如帳戶屬於需要封閉測試的新個人帳戶，依 Play Console 顯示的測試人數及持續日數要求完成測試
- [ ] 檢查預先發佈報告、Android vitals 及權限警告
- [ ] 使用 `release-notes-zh-HK.txt` 填寫版本資訊
- [ ] 所有必填聲明完成後提交審核

## 簽名檔保管

- [ ] 把 upload keystore 及密碼檔分別備份到兩個安全位置
- [ ] 不把 keystore、`android/key.properties` 或密碼提交到版本控制
- [ ] 把 `upload_certificate.pem` 上載或保留作 Play Console 核對用途
