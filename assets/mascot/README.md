# 吉祥物圖檔

把 Grok / Gemini 產好的四款心情圖放這裡,檔名**必須**對應心情(小寫):

```
assets/mascot/happy.png     # 開心（全清/完成率高）
assets/mascot/calm.png      # 平靜（預設）
assets/mascot/nudge.png     # 提醒（有事快到期）
assets/mascot/anxious.png   # 焦慮（積壓/逾期多）
```

- 檔名來自 `MascotMood` 列舉名(happy/calm/nudge/anxious),`MascotBadge` 直接用
  `assets/mascot/${mood.name}.png` 載入。
- 建議:正方形、置中、奶油底或透明背景皆可(會被裁成圓形)。
- **沒放圖也沒關係** —— `MascotBadge` 會自動退回程式畫的佔位臉,app 照常運作。
- 換高解析 / 多倍圖時可放 `2.0x/`、`3.0x/` 子資料夾(Flutter 自動挑),檔名不變。
