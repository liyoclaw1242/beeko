# Mochi 🍡

本地優先（local-first）的語音生活管理 App。
核心：**STT 捕捉待辦 → 背景辨識（繁中台灣 + 英文）→ 結構化進本地加密 DB → 吉祥物提醒**。
資料只在手機本地;只有在「文字 → 結構化」需要時,才可選地透過 tunnel MCP 送 AI。

> `mochi` 是暫定的專案 / 吉祥物名稱,可隨時改(改 `pubspec.yaml` 的 `name`、
> `flutter create` 的 `--project-name`,以及 import 路徑前綴)。

---

## 完成設定(裝好 Flutter 後)

目前 repo 是**手寫的原始碼骨架**,還缺 Flutter 本身與 native 資料夾。步驟:

```bash
# 1) 安裝 Flutter（若尚未安裝；屬系統變更，請依 SECURITY-POLICY 流程）
#    https://docs.flutter.dev/get-started/install

# 2) 在專案根目錄補上 ios/android 等 native 資料夾（不會覆蓋既有 lib/、pubspec）
cd mochi
flutter create . --org com.liyo --project-name mochi --platforms=ios,android

# 3) 抓依賴
flutter pub get

# 4) 產生 drift 程式碼（database.g.dart 等）
dart run build_runner build --delete-conflicting-outputs

# 5) 跑起來
flutter run
```

> 若 `flutter create .` 提示要覆蓋 `lib/main.dart`,選 **不要覆蓋**(`n`)。

### 還需要手動接的原生設定
- **SQLCipher**:`sqlcipher_flutter_libs` 會替換底層 sqlite;iOS 需 `pod install`(flutter 會自動跑)。
- **麥克風權限**:iOS `Info.plist` 加 `NSMicrophoneUsageDescription`;Android `RECORD_AUDIO`。
- **本地通知**:iOS 需要 `flutter_local_notifications` 的 AppDelegate 設定 + 通知權限;Android 13+ 需 `POST_NOTIFICATIONS`。
- **Widget**:`home_widget` 需各自建 iOS WidgetKit extension / Android AppWidget(原生,參見套件文件)。
- **whisper 模型**:`small-q5_1` 不打包進 bundle,首次啟動下載到 `assets/models/`(見 STT 流程)。

---

## 架構分層

```
lib/
├─ main.dart                     # 進入點（精簡）
├─ app.dart                      # MaterialApp + 套主題
├─ core/
│  ├─ design/                    # ── Design System ──
│  │  ├─ tokens/                 #   原始 token（值，無語意）
│  │  │  ├─ app_colors.dart      #     色票
│  │  │  ├─ app_typography.dart  #     字體（Fraunces 襯線 + Inter sans）
│  │  │  ├─ app_spacing.dart     #     4pt 間距尺度
│  │  │  ├─ app_radii.dart       #     圓角
│  │  │  ├─ app_shadows.dart     #     暖調柔和陰影
│  │  │  └─ app_durations.dart   #     動效
│  │  └─ theme/
│  │     ├─ app_palette.dart     #   語意層（ThemeExtension）+ 吉祥物心情色
│  │     └─ app_theme.dart       #   組裝 ThemeData + context.palette / context.text
│  └─ db/                        # ── 本地加密 DB（drift + SQLCipher）──
│     ├─ database.dart           #   連線（金鑰存 Keychain）+ migration
│     ├─ converters/enums.dart   #   列舉（intEnum，只可往後加）
│     └─ tables/                 #   captures / tasks / reminders / tags / daily_stats
├─ ui/components/                # ── 套用 token 的共用組件 ──
│  ├─ app_button.dart            #   藥丸按鈕（primary/secondary/ghost/danger）
│  ├─ app_card.dart             #   大圓角暖底卡片
│  ├─ app_chip.dart             #   分類藥丸 chip
│  └─ mascot_badge.dart         #   吉祥物（程式畫佔位，可換插畫/Rive）
└─ features/
   └─ home/                      #   示範首頁 + 吉祥物心情推導
```

**取色規則**:組件只透過語意層 `context.palette.xxx`,**不**直接引用 `AppColors`。
換品牌色 / 做深色 / 微調,只改 `app_palette.dart` 一個檔。

---

## Design Tokens 對照(取自參考設計:暖奶油 + 鼠尾草綠 + 珊瑚半色調)

| 語意 | 值 | 用途 |
|------|----|----|
| `bg` | `#F6EFE4` 奶油 | 主背景 |
| `bgSubtle` | `#F1E6DB` 粉奶油 | 次要背景 |
| `surface` | `#FBF7F0` | 卡片 |
| `actionFill` | `#8AACA6` 鼠尾草綠 | 主按鈕(深色文字) |
| `accent` | `#E58E76` 珊瑚 | 強調 / 插圖點綴 |
| `textPrimary` | `#221E18` 暖近黑 | 主文字 |
| `success` | `#6BA68A` | 完成勾選 |
| 吉祥物心情 | sage / teal / 黃 / 珊瑚 | happy / calm / nudge / anxious |

字體:標題 **Fraunces**(編輯感襯線)、內文 **Inter**。
目前用 `google_fonts` 執行期下載;要完全離線把字檔放 `assets/fonts/` 並改用內建(pubspec 已備註解)。

---

## 資料模型重點(見 `core/db/`)

- **Capture → Task 分離**:錄音先進 `captures`(inbox),STT/AI 背景補欄位,整理後才成 `tasks`。
- **聲音不出機**:`captures.audioPath` 只存本地路徑,DB 不存音檔。
- **STT 雙欄**:`transcript`(whisper 原始)+ `transcriptNormalized`(OpenCC s2twp 後)。
- **AI 解析審核**:AI 產的 task `needsReview=true`,使用者確認前可改;`aiRawResponse` 整包留存可重放。
- **吉祥物心情不存欄位**:由 `daily_stats` 即時算(見 `features/home/mascot_mood.dart`)。
- **migration**:改 schema → `schemaVersion++` + 補 `onUpgrade`,並用
  `dart run drift_dev make-migrations` 產 golden 驗證,保護本地資料。

---

## 尚未實作(下一步候選)

- [ ] 捕捉流程狀態機:錄音 → 16kHz PCM → 背景 whisper → OpenCC → (可選)AI → inbox
- [ ] whisper.cpp 整合(社群 package 先驗證繁中/量化,再評估自接 FFI)
- [ ] 本地通知排程 + 吉祥物語氣文案
- [ ] iOS/Android Widget(吉祥物狀態 + 進錄音捷徑)
- [ ] tunnel MCP 解析:只送文字、預設關、使用者可見開關
- [ ] 備份/匯出(加密檔 → iCloud/檔案;local-first ≠ local-only)
