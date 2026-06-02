// DB 用的列舉。drift 以 `intEnum` 存整數索引。
//
// ⚠️ 規則：只能往後追加，不可重排既有順序（索引一旦上線就綁定資料）。
// 需要淘汰某值時保留佔位、不要刪除。

/// STT 辨識狀態（背景流程）
enum SttStatus { pending, processing, done, failed }

/// AI 語意解析狀態（送 tunnel MCP，預設 notRequested）
enum AiParseStatus { notRequested, pending, done, failed, skipped }

/// Capture 在 inbox 的兩段式生命週期
enum CaptureStage { inbox, processed, archived, discarded }

/// 捕捉來源
enum CaptureSource { voice, text, widget }

/// Task 來源
enum TaskSource { voice, manual, ai }

/// Task 狀態
enum TaskStatus { pending, done, cancelled }

/// 提醒狀態
enum ReminderStatus { scheduled, fired, dismissed, cancelled }

// ── 聊天訊息（方案 B：對話即資料來源）──────────────

/// 誰說的
enum MessageRole { user, beeko, system }

/// 氣泡型態（決定怎麼渲染）。⚠️ 只可往後加(intEnum 綁定索引)。
enum MessageKind { text, voice, taskCard, aiProposal, command, commandCard }

/// 訊息送出狀態（驅動氣泡 UI）
enum MessageStatus { sending, sent, failed }
