# whisper 模型

此資料夾用於存放 whisper.cpp 模型(例如 `ggml-small-q5_1.bin`)。

- **不打包進 app bundle**(體積太大)—— 改為首次啟動時下載到 app 文件目錄。
- 此 README 只是讓 Flutter 不把這個宣告的 asset 目錄當成空目錄而報錯。
- 實際模型檔請勿 commit(見 `.gitignore`)。
