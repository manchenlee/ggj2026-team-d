# 編劇與美術交接

data 內為 UTF-8 JSON 暫代資料。這批原型資料可直接調整後重啟測試。正式劇本以 AGENTS.md 指定的試算表為準，待欄位確認後依團隊流程以 LocalizationSync 同步支援的內容。請勿手改試算表或同步產物。遊戲本身不連網。

## 劇本

- prologue.json 根物件含 dialogue。
- dreams.json 依序以 lust、wealth、power 其中之一，字串 "1" 到 "5"，以及 positive 或 negative 索引。即使只玩三天也需保留五天資料。
- endings.json 使用路線加 _good 或 _bad，例如 wealth_good。
- ui.json 管理祭壇的動態文字，day 依序保留 %d、%d、%s。固定按鈕文字在各場景。

例如要修改財慾第二天出現負向結果時的夢境，在 dreams.json 找到 wealth → "2" → negative，替換該物件的 dialogue 陣列。依序新增每句，speaker 可為空字串，text 不可空白。每句可指定 background 與 portrait，未填就清除該圖。

```json
{
  "dialogue": [
    {"speaker": "？？？", "text": "【暫代】第一句", "background": "", "portrait": ""},
    {"speaker": "", "text": "【暫代】第二句"}
  ]
}
```

## 祭壇與圖片

miracles.json 使用與夢境相同的索引。每個分支至少一個物件，id 全檔唯一，使用英數與底線。position 是相對祭壇中央的設計像素偏移，向右及向下為正。多件物品依陣列次序繪製，請錯開座標。

```json
{
  "objects": [
    {"id": "wealth_day2_negative", "texture": "", "position": [0, 0],
     "placeholder_label": "【暫代】財慾・第 2 天・負向結果・奇蹟"}
  ]
}
```

將授權可用的執行期圖片匯入 assets 下對應分類，保留原稿並記錄作者與授權。將 texture、background 或 portrait 填為完整路徑，例如 res://assets/altar/wealth_day2_negative.png。奇蹟圖按比例置中於 760 × 360 區域。空白或遺失時顯示 placeholder_label，對話圖片則留白。無效路徑會產生 ART_MISSING 警告。

調整 scenes/narrative.tscn 的 stage、scenes/altar.tscn 的 display 或標題與路線場景即可更換版面。保留腳本使用的唯一節點名稱與訊號。修改後執行 GAME_DESIGN.md 的驗證指令。若啟動失敗，依 JSON_INVALID 行號或 CONTENT_INVALID 分支修正資料。
