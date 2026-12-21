# 編劇與美術交接

data 內為 UTF-8 JSON。已同步序章、三天共同事件、第二天起床、三條路線的夢境、現實與結局。延長測試天數的內容仍用暫代資料。請勿手改試算表或同步產物。遊戲本身不連網。

## 更新序章

從 [劇本試算表](https://docs.google.com/spreadsheets/d/1aBYPqxKUKs0q1oFaLDVhRhbtwn5MSdrZr2QSAjKOEGI/edit?gid=0) 的「序章」分頁下載 CSV。使用 Godot 4.6.2 與本機已安裝的 LocalizationSync 1.0.0，在專案根目錄執行以下指令。若 godot 已在 PATH，可省略 --godot 參數。

```sh
python3 tools/import_prologue.py ~/Downloads/序章.csv --godot /Applications/Godot.app/Contents/MacOS/Godot
```

匯入時將「旁白」轉成空字串，保留姓名欄空間。點擊畫面任意位置推進對話，遇到選項時只接受選項按鈕。

A–E 欄依序為角色、對話、場景、流程演出和無標題的選項欄。工具把台詞和按鈕轉成鍵與 zh_TW 欄，在暫存專案呼叫 LocalizationSync 的下載回呼，再由 Godot 匯入並逐字核對翻譯。只有驗證成功才替換 data/prologue.json。外掛保留在本機 addons，執行遊戲及 CI 不需要重新同步。

試算表沒有 ID 欄，工具以各段的 KEYS 清單配對語意 ID。增刪或調換台詞時須同步調整清單並檢查差異，同段等量調換無法自動偵測。D 欄的擲筊、晚餐、燒對應 cast、eat、burn，E 欄用來核對選項與願望路線。選擇後先進入擲筊段，遇到燒掉它或吃掉它標記才切換匯入段落，空白註記沿用當前段落。scene、cue、options 保留原始資料，演出註記不會自動播放動畫。

## 更新第一天

依序提供「每天的共同事件」、「權慾線_DAY1夢境」、「愛慾線_DAY1夢境」、「財慾線_DAY1夢境」四份 UTF-8 CSV，使用與序章相同的 Godot 和 LocalizationSync。

```sh
python3 -B tools/import_day_one.py common.csv power.csv lust.csv wealth.csv --godot /Applications/Godot.app/Contents/MacOS/Godot
```

共同事件只讀到第 17 列，三張夢境讀取全部台詞。data/day_one.json 的 intro 為共同開場，good 為巧克力，bad 為洋芋片，bedtime 為兩種供品共用的睡前對話，power、lust、wealth 分別為權慾、愛慾、財慾夢境。空白角色名保留為空字串。scene 與 cue 保存場景及演出註記。增刪或重排台詞時同步檢查 NAMES 語意 ID，匯入失敗會保留舊檔。

## 更新第二天起床對話

將「DAY2_起床」工作頁匯出為 UTF-8 CSV，執行以下指令。

```sh
python3 -B tools/import_day_two_wake.py wake.csv --godot /Applications/Godot.app/Contents/MacOS/Godot
```

匯入器依序讀取 A–E 欄的角色、對話、場景、演出和備註。主角房間 15 句、神明廳 9 句，旁白角色名為空字串。增刪或重排時需核對 ROOM 和 ALTAR 的語意 ID。通過 LocalizationSync 逐字核對後才會替換 data/day_two_wake.json。

## 更新第二天至結局

以工作頁原名將「每天的共同事件」、愛慾線與權慾線的 DAY2 現實、DAY2 夢境、DAY3 現實、DAY3 夢境及 DAY4 結局，連同「財慾線_DAY2現實」「財慾線_DAY3現實」「財慾線_DAY4結局」匯出至同一資料夾，共 14 份 CSV。例如「愛慾線_DAY2現實.csv」。

```sh
python3 -B tools/import_later_days.py ~/Downloads --godot /Applications/Godot.app/Contents/MacOS/Godot
```

共同事件的第 19–39 列及第 41–88 列由此工具處理。依編劇確認，第 25、26 列在遊戲裡分別由筊杯、我發言。角色欄已修正的 CSV 也可直接匯入。分支以 B 欄「白線」「黑線」標題或 D、E 欄的「【白線】」「【黑線】」註記為界。分支註記所在列是分支的第一句台詞。愛慾線 E 欄的 DAY2 現實條件會轉為 requires_reality_2，其餘演出與備註保留在 cue 和 note。

DAY2 第 21、26 列的回話保留原本的 after ID，播放完回話才擲筊。DAY3 第 41–43 列使用主角房間，從第 44 列切回神明廳。

匯入器依路線、事件、分支及段內順序產生 ID。調整列數時須核對 common 的區間及 SHEETS 的各段句數。LocalizationSync 驗證成功後才會替換 data/later_days.json。台詞維持原字級，測試會列出需人工調整換行的 ID。assets/fonts/dialogue_symbols.ttf 為專案自製的兩個顏文字補充字形（˘、◡）。

## 劇本

- prologue.json 的 dialogue 是共通台詞，choices 是按鈕文案，branches 依動作索引台詞，routes 是願望按鈕文案。
- dreams.json 依序以 lust、wealth、power 其中之一，字串 "1" 到 "5"，以及 positive 或 negative 索引。即使只玩三天也需保留五天資料。
- 三條路線的結局都從 later_days.json 的 ending 讀取，各分支最後一筆為黑幕字幕。舊版 endings.json 已停用。
- ui.json 管理祭壇的動態文字，day 依序保留 %d、%d、%s。固定按鈕文字在各場景。

財慾第二、三天夢境使用獨立匯入器。將「財慾線_DAY2夢境.csv」放入同一資料夾後執行 `python3 -B tools/import_wealth_dream.py ~/Downloads --godot /Applications/Godot.app/Contents/MacOS/Godot`，同步到 dreams.json 的 wealth → "2"。匯入「財慾線_DAY3夢境.csv」時加上 `--day 3`，只更新 wealth → "3"。E 欄標示兩條分支的第一句，第 17 列只有角色名，略過不播放。

尚未同步的夢境可以以下列格式編輯。依序新增每句，speaker 可為空字串，text 不可空白。每句可指定 background 與 portrait，未填就清除該圖。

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

將授權可用的執行期圖片匯入 assets 下對應分類，保留原稿並記錄作者與授權。將 texture、background 或 portrait 填為完整路徑，例如 res://assets/altar/wealth_day2_negative.png。奇蹟圖按比例置中於 760 × 360 區域。奇蹟與對話圖片空白或遺失時均留白。placeholder_label 保留於資料中，不在遊戲畫面顯示。無效路徑會產生 ART_MISSING 警告。

調整 scenes/narrative.tscn 的 stage、scenes/altar.tscn 的 display 或標題與路線場景即可更換版面。保留腳本使用的唯一節點名稱與訊號。修改後執行 GAME_DESIGN.md 的驗證指令。若啟動失敗，依 JSON_INVALID 行號或 CONTENT_INVALID 分支修正資料。

序章祈求句依驚嘆號分段，第二、三次重複依序增加一倍、兩倍 emphasis_step（可在 narrative 場景調整）。驚嘆號跟隨前面的字級。下一句在畫面正中央淡入預設筊杯（fade_duration 預設 0.6 秒），直到選定動作。

權慾線黑結局的兩句重複台詞沿用前一句編號加後綴（power_ending_negative_10b、10c），後續 ID 維持不變。可在 narrative 場景的 erosion_strength 依 ID 調整遮蔽比例（0 到 1）。前兩字保留，符號只影響畫面。執行 godot --headless -s tests/erosion_test.gd 檢查三階段侵蝕與換行。
