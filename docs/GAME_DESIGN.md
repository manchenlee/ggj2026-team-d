# 黑天鵝遊戲原型

使用 Godot 4.6.2 開啟 project.godot，按 F5。桌面設計尺寸為 1920 × 1080，視窗縮放維持 16:9。主場景是 scenes/main.tscn。

序章、夢境與結局的對白預設每秒顯示 20 字，可在 words 下的 typewriter 節點調整 Characters Per Second。按滑鼠左鍵或 ui_accept 可立即顯示整段，再按一次繼續。奇蹟的 message 目前為空，不會延遲繼續按鈕。

## 流程與分工

1. 在 title 按開始遊戲。序章選擇「聽聲音的話擲筊」後，男人、錢、權力分別進入 lust、wealth、power。序章擲筊不記入每日結果。「把一對翅膀當晚餐」與「燒毀！」各自播放 BAD END 後回標題。
2. altar 每日只接受一份供品。擲筊一次後就記錄結果，按繼續進入夢境。
3. narrative 根據路線、當天與當次結果播放夢境。返回祭壇後，當天的奇蹟會留在畫面上等待玩家按繼續。
4. 非最後一天才增加天數。最後一天則依正向結果次數判定該路線的好壞結局。讀完回到標題，下次開始時清空紀錄及奇蹟。

core/game_manager.gd 集中管理狀態與階段，正向與負向結果的次數分別用 history.count("positive") 和 history.count("negative") 取得。core/divination.gd 獨立擲筊，可設定 rng.seed 重播亂數。scenes/main.gd 串接畫面訊號和資料。narrative/narrative_loader.gd 啟動時驗證離線內容。資料規格見 [DATA_FORMAT.md](DATA_FORMAT.md)。

擲筊結果 positive（正向結果）與 negative（負向結果）僅代表敘事傾向，兩者都會進入夢境並觸發奇蹟。供品與結局仍使用 good 和 bad。

## 機率偏移條

新遊戲從 50 開始。偏移條左白右黑，無數字。滑鼠移入良好供品時指針與分界往右移，不良供品往左移，預覽可移動距離的 30%（祭壇的 hover_bias_fraction），移開即復原。選定後從鎖定值偏移 10 點。擲筊結束才鎖定，隔天沿用。動畫預設 0.4 秒，可在 altar 場景的 probability_bar 節點調整 duration。

本次正向機率取供品基礎機率，加上「上次鎖定值 − 50」個百分點，限制在 0% 到 100%。例如第一天選良好供品，正向機率為 80%，擲筊後鎖定 60。第二天選良好供品為 90%，選不良供品為 30%。

## 暫定參數

在 Inspector 開啟 config/game_config.tres，修改並儲存，重新執行。預設值在 config/game_config.gd。

| 欄位 | 預設 | 用途 |
| --- | --- | --- |
| offering_shift | 10 | 每份供品的偏移量，可設 1 到 50 點，累積值限制在 0 到 100 |
| total_days | 3 | 可設 1 到 5 天 |
| good_offering_positive_probability | 0.8 | 良好供品出現正向結果的基礎機率 |
| bad_offering_positive_probability | 0.2 | 不良供品出現正向結果的基礎機率，必須低於良好供品 |
| positive_ratio_threshold | 0.5 | 正向結果比例須嚴格超過此值，平手為壞結局 |
| replace_miracles | true | 顯示新奇蹟時替換前次物件。關閉時請錯開各日座標 |
| debug_enabled | false | 限除錯版本使用 |

## 驗證

開啟 debug_enabled 後，標題按 3 或 5 選天數。開始後每次擲筊前按 1 強制下一次為正向結果、2 強制下一次為負向結果、0 恢復隨機。按 I 在輸出面板查看路線、日期、總天數、階段、歷史與下一次指定結果。每條路線玩兩次，一次全部指定正向結果，另一次全部指定負向結果，即可看到六個結局。

將 Godot 4.6.2 執行檔放入 PATH 並命名為 godot。使用 tools_requirements.txt 指定的 gdtoolkit。從專案根目錄執行以下指令。

```sh
gdlint config core narrative scenes tests
gdformat --check config core narrative scenes tests
godot --headless --import
godot --headless --quit-after 3
godot --headless -s tests/game_test.gd
mkdir -p /tmp/ggj_web
godot --headless --export-release Web /tmp/ggj_web/index.html
python3 -m http.server 8096 --bind 127.0.0.1 --directory /tmp/ggj_web
```

測試交替指定正向與負向結果，以一票差距覆蓋三天與五天的所有結局，並使用固定種子檢查兩種供品各自出現正向結果的基礎機率。Web 需安裝同版匯出範本，瀏覽 http://127.0.0.1:8096/ 。單執行緒版本利用 scenes/web_font.gd 從瀏覽器字型繪製原型所需字元，裝置須具備繁中字型。正式長篇劇本應改用團隊核准的字型並移除這段原型處理。

既有 LocalizationSync 位於 Git 忽略的 addons 目錄，乾淨簽出時編輯器可能警告並停用它。離線遊戲及測試不需此外掛。
