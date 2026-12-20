# NexaOsmium for HarmonyOS NEXT

[English](README.md) | [简体中文](README.zh-Hans.md) | **繁體中文** | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Español](README.es.md) | [Русский](README.ru.md) | [Português](README.pt.md)

**NexaOsmium** 是 Osmium 的第三方社群專案，致力於打造最好用的 HarmonyOS NEXT 平台 Osmium 用戶端，使用 **ArkTS** 與 **ArkUI** 建構，連接 Osmium 官方帳號與信令服務。軟體本體由 **NexaCloud** 實際營運和維護，內核由 **Osmium Team** 維護，本專案參加 **SinoFlare NorthStar Initiative** 計畫。

- 應用名稱：**NexaOsmium**
- 用戶端版本：**1.1.0**
- 內核版本：**1.3.1.0**
- 協定版本：**1.3.1.0**
- 官方 GitHub：[github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- 官方網站：無
- 營運與維護：**NexaCloud**（軟體本體）· **Osmium Team**（內核）
- 回饋與說明：**support@nexacloud.cn** 或 [GitHub Issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- 開源授權：**NexaOsmium 非商業授權條款 1.0**（詳見 [LICENSE](LICENSE)）
- 本專案參加 **SinoFlare NorthStar Initiative** 計畫

## 功能特色

- **首次啟動引導**：語言選擇（HarmonyOS 風格圓圈單選、支援搜尋，涵蓋 10 種語言）→ 裝置形態選擇（手機、三摺疊、電腦、摺疊電腦、平板），選擇結果會持久化並可在設定中修改；啟動時不再顯示開屏動畫或歡迎頁。
- **依裝置形態適配**：電腦與摺疊電腦採用 Windows 風格版面（側邊欄 + 標題列）；三摺疊、平板與手機依視窗寬度與摺疊狀態自適應重排。
- **全新視覺**：墨紙單色編輯風格（Ink & Paper）——暖炭黑 `#111110` / 暖紙白 `#F1EFE9` 雙主題；介面不使用任何高飽和強調色，主要操作採用「墨色反轉」按鈕（深色主題為象牙白底深字，淺色主題為近黑底紙白字），搭配細髮絲描邊與小圓角（按鈕 10、標籤 6、卡片 12），僅保留低飽和語意色用於狀態點與錯誤提示；幾何「N」標誌與全套應用圖示；所有圖示均使用 `SymbolGlyph`（`sys.symbol.*`，經 `Icons.ets` 對應）。
- **真實帳號流程**：登入、註冊、電子郵件驗證碼、找回密碼、兩步驟驗證（2FA）、通行金鑰登入、通行金鑰管理、圖形驗證碼挑戰，全部對接 Osmium 官方真實介面。
- **第三方平台綁定與登入**：支援使用 Google / QQ / 微信帳號登入，以及在「我的」中綁定或解除第三方平台帳號；授權在系統瀏覽器中完成，應用程式透過輪詢自動取得結果，綁定狀態與可用平台均由伺服器即時回傳。
- **真實串流**：WSS 信令、UDP 傳輸、AES-256-GCM 加密媒體與原生視訊解碼；裝置探索、配對、連線歷史、快速啟動均使用官方真實資料。工作階段內提供控制中心（畫質預設、音訊轉發、中斷連線）與底部工具列（點控、鍵盤、請求重新整理關鍵影格、控制、中斷）。
- **應用程式鎖**：預設關閉，可在設定中開啟。4 位數字密碼僅儲存在本機，不會上傳伺服器；使用 PBKDF2-SHA256（10 萬次迭代）與隨機鹽派生金鑰，並內建失敗次數限制、冷卻鎖定與舊版雜湊自動升級。
- **手寫筆壓感偵測**：在「設定 → 控制與輸入 → 手寫筆壓感」中提供壓感偵測畫板，基於 HarmonyOS 原生觸控事件即時顯示輸入來源（手寫筆 / 手指 / 滑鼠 / 其他）、正規化壓力與峰值、原始壓感、傾斜角與座標，筆畫粗細隨壓力變化；實際壓感取決於裝置與相容手寫筆，Osmium 串流協定暫未定義壓感欄位。
- **二維碼掃描**：HarmonyOS Scan Kit 相機預覽與相簿辨識，支援手動輸入裝置碼。
- **多語言**：简体中文、繁體中文、English、日本語、한국어、Français、Deutsch、Español、Русский、Português，切換後即時生效。

## 版本資訊

| 元件 | 版本 |
| --- | --- |
| NexaOsmium | 1.1.0 |
| Osmium 內核 | 1.3.1.0 |
| 協定版本 | 1.3.1.0 |
| 開源授權 | NexaOsmium 非商業授權條款 1.0 |

## 更新日誌

### 1.1.0

1. 品牌升級為 NexaOsmium，啟用全新 Logo、應用名稱、開屏與登入頁。
2. 重構全部頁面 UI，統一淺色 / 深色主題設計語言。
3. 新增首次啟動引導：全球語言選擇 → 裝置形態選擇。
4. 依裝置形態適配介面，電腦形態採用 Windows 風格側邊欄與標題列版面。
5. 最佳化應用程式鎖介面並提升安全性（PBKDF2-SHA256、失敗次數限制與冷卻鎖定）。
6. 移植 GitHub Android 版註冊、找回密碼、2FA 與通行金鑰流程（真實介面）。
7. 新增第三方平台帳號綁定與第三方登入（Google / QQ / 微信，真實 OAuth 流程）。
8. HarmonyOS Design 風格元件：系統控制項、細分割線、扁平全寬底部標籤列，統一淺色 / 深色主題與各二級頁面。
9. 更新專案資訊與多語言文案。
10. 修復底部導覽列遮擋：為系統手勢區預留安全高度，四個分頁內容底部留白，導覽列始終可見且不遮擋內容。
11. 純黑 / 純白單色視覺：深色純黑 `#000000`、淺色純白 `#FFFFFF` 畫布，中性灰階卡片與髮絲分割線，單一鈷藍強調色只用於按鈕、開關與連結；移除全部裝飾性漸層、光暈、模糊球與彩色陰影，底部導覽改為扁平全寬標籤列。
12. 註冊頁在伺服器關閉註冊時顯示清晰說明，並提供 Google 帳號登入入口（伺服器目前僅開放 Google OAuth，電子郵件註冊介面回傳關閉）。
13. 分頁支援左右滑動切換，底部導覽固定並即時連動選取狀態；內容區自動避開系統手勢區。
14. 新增「手寫筆壓感」偵測頁（設定 → 控制與輸入）：透過 ArkUI 觸控事件識別手寫筆輸入來源，即時顯示壓力百分比、峰值壓力、原始壓感（0–65535）、傾斜 X/Y 與座標，並依壓力動態調整畫板筆畫粗細；手指輸入可正常書寫並提示未偵測到手寫筆。受限於 Osmium 串流協定無壓感欄位，目前壓感僅在本機偵測與顯示。
15. 視覺與互動重設計：移除啟動開屏動畫與首次引導歡迎頁；啟用暖炭黑 / 暖紙白與餘燼橙的新設計系統，重繪幾何「N」標誌與全套應用圖示；重構裝置操作面板（「連線到裝置」主要操作 + 分組次要操作）、側邊欄與頂列；重做串流工作階段 HUD、控制中心面板、底部工具列、鍵盤輸入列及連線 / 錯誤 / 中斷介面，並將工作階段底列中無實際截圖實作的「截圖」入口替換為真實可用的「重新整理」（向主機重新請求關鍵影格），同時移除工作階段控制面板中沒有協定實作的麥克風 / 剪貼簿預留開關；設定頁開關強調色統一為餘燼橙；同步移除各頁面遺留的冷藍色硬編碼。
16. 第三次視覺重設計「墨紙 Ink & Paper」：全面移除餘燼橙等高飽和強調色與漸層，介面轉為單色編輯排版風格；主要操作統一為平直的墨色反轉按鈕（左對齊文字 + 尾部箭頭，深色主題象牙白底、淺色主題近黑底），卡片與彈層收緊為 10–12 圓角並加細髮絲描邊；開關、滑桿、分段控制項、單選、步驟列、底部導覽啟用態全部改為中性墨色；錯誤 / 成功提示改為中性描邊條 + 低飽和語意圖示；設定頁、我的、關於、登入、註冊、找回密碼、兩步驟驗證、通行金鑰、應用程式鎖、二維碼掃描、被控、手寫筆壓感與訊息中心同步完成單色化；「關於」與說明入口的 GitHub 連結更新為 `github.com/NexaCloud-CN/NexaOsmium`。
17. 授權與文件更新：開源授權由 MIT 切換為 **NexaOsmium 非商業授權條款 1.0**（允許非商業使用、修改與分發並保留聲明；未經 NexaCloud 書面授權，禁止透過應用程式商店、應用市場、套件管理員、軟體分享站等管道發布或分發，經著作權人 NexaCloud 個別書面許可除外；附加限制與其他條款衝突時以附加限制為準）。新增以英文為預設、涵蓋 10 種語言的多語言 README，並同步更新應用程式內關於頁與多語言授權說明。
18. 專案資訊更新：官方儲存庫更新為 github.com/NexaCloud-CN/NexaOsmium；明確 NexaOsmium 為 Osmium 第三方社群專案，致力於打造最好用的 HarmonyOS NEXT 平台 Osmium 用戶端，軟體本體由 NexaCloud 實際營運和維護，內核由 Osmium Team 維護，本專案參加 SinoFlare NorthStar Initiative 計畫；移除官方網站入口，新增「回饋與說明」對話框（寄送郵件至 support@nexacloud.cn 或在 GitHub 提交 Issue）；README 新增愛發電支持連結（應用程式內不顯示）；授權附加限制擴展至 APK、HAP、IPA、APPX/MSIX 等任何安裝套件及應用程式商店、應用市場、軟體分享站等管道，並明確未經 NexaCloud 授權禁止上架應用程式商店。

## 建置環境

- HarmonyOS NEXT SDK 6.0.2 (API 22) 或更高版本
- HarmonyOS 命令列建置工具（hvigor）
- Node.js 18+

## 建置

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

未簽署套件輸出至：

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

安裝到裝置之前，請使用您自己的 HarmonyOS 簽章憑證與 Profile 簽署。

## 專案結構

```text
AppScope/                     應用層級設定與圖示資源
entry/src/main/ets/
  common/                     主題、圖示對應、多語言、響應式版面
  components/                 通用 UI 元件與首次啟動引導
  models/                     帳號、裝置、工作階段與 API 資料模型
  pages/                      頁面（首頁、工作階段、設定、關於、語言、應用程式鎖等）
  services/                   Osmium API、裝置身分、工作階段控制與被控服務
  services/proto/             協定實作（Wire、Crypto、UDP、信令）
  views/                      主分頁檢視
entry/src/main/resources/     圖示與靜態資源
docs/                         協定與被控說明
```

## 安全與隱私

- 儲存庫中不包含任何帳號憑證、存取權杖、裝置金鑰、主機名稱或裝置碼。
- 登入狀態與配對金鑰均在執行時產生，僅儲存在應用程式沙箱（HarmonyOS Preferences）。
- 應用程式鎖密碼僅以加鹽派生雜湊儲存在本機，不會上傳到伺服器。
- 用戶端僅連線 Osmium 官方介面，不包含遙測或第三方統計。

## 開發與營運

- **NexaCloud** — 軟體本體營運與維護 — [github.com/NexaCloud-CN/NexaOsmium](https://github.com/NexaCloud-CN/NexaOsmium)
- **Osmium Team** — 內核維護
- 本專案參加 **SinoFlare NorthStar Initiative** 計畫

## 回饋與說明

- 電子郵件：[support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues：[github.com/NexaCloud-CN/NexaOsmium/issues](https://github.com/NexaCloud-CN/NexaOsmium/issues)
- 支持專案：[愛發電 — ifdian.net/a/singapore](https://ifdian.net/a/singapore)（僅列於 README，應用程式內不顯示）

## 開源授權

本專案採用 **NexaOsmium 非商業授權條款 1.0**，完整英文授權條款見 [LICENSE](LICENSE)。

- 允許非商業使用、修改與分發，需保留著作權聲明與授權聲明。
- **附加限制——應用程式商店、應用市場、軟體套件與軟體分享站分發**：儘管本授權條款有任何其他規定，你不得以任何形式（包括但不限於 APK、HAP、IPA、APPX/MSIX 或任何其他安裝套件），透過任何應用程式商店、應用市場、套件管理員、軟體分享站、下載站、儲存庫或類似分發管道，發布、分發或提供本軟體或其任何衍生作品。此禁止包括但不限於：
  - 華為應用市場（Huawei AppGallery）
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - 任何第三方 APK、HAP、IPA 或其他軟體套件託管站點、軟體分享站、下載站、儲存庫或市場（包括免費與付費軟體分享站）
- 無論分發是否免費或是否具有商業目的，本禁止均適用。透過此類管道分發需獲得著作權人 NexaCloud 的個別書面授權。就本附加限制而言，著作權人為 NexaCloud。未經 NexaCloud 授權，本專案禁止上架任何應用程式商店。
- 優先聲明：本附加限制與授權條款其他條款衝突時，以本附加限制為準。

> In the event of any conflict between this Additional Restriction and any other provision of this license, this Additional Restriction controls.

## 免責聲明

NexaOsmium 是面向 Osmium 生態的社群用戶端，請僅用於存取你擁有或已獲明確授權的裝置與帳號。
