# 黑天額魔神教

標題畫面暫用祭壇背景與動態燭光，按下「開始遊戲」後進入序章。

使用 Godot 4.6.2 開啟 project.godot，按 F5。桌面設計尺寸為 1920 × 1080，視窗縮放維持 16:9。主場景是 scenes/main.tscn。

序章、夢境與結局的對白預設每秒顯示 20 字，可在 words 下的 typewriter 節點調整 Characters Per Second。按滑鼠左鍵或 ui_accept 可立即顯示整段，再按一次繼續。奇蹟的 message 目前為空，不會延遲繼續按鈕。

進入夢境與夢醒回祭壇時，畫面會先轉黑，全黑後換景，再顯示新畫面。轉場期間暫停對話輸入與打字。可在主場景的 black_fade 節點調整 Fade Duration，預設每段 0.6 秒，合計 1.2 秒。其他畫面也可重用 scenes/black_fade.tscn，呼叫 play 時傳入全黑時要執行的同步函式。

## 流程與分工

1. 在 title 按開始遊戲。序章選擇「聽聲音的話擲筊」後，男人、錢、權力分別進入 lust、wealth、power。序章的手與筊同步淡入，筊顯示在手的前方。序章擲筊不記入每日結果。「把一對翅膀當晚餐」與「燒毀！」各自播放 BAD END 後回標題。
2. 第一天選願望後播放共同事件第 2–3 列。選巧克力或洋芋片後先播第 4 或 9 列，擲筊後按繼續，播放第 5–8 或 10–13 列，兩條分支都接第 14–17 列的睡前對話，再進入夢境。權慾、愛慾與財慾第一天各自共用一版夢境，正負結果仍分開記錄。
   altar 每日只接受一份供品。左白、右黑依序為第一天巧克力與洋芋片、第二天滷肉飯與豬血湯、第三天烤鵝與魚翅羹。選供品時隱藏手和筊，準備擲筊時手貼齊畫面下緣。手與筊均以單幀原尺寸顯示。擲筊一次後就記錄結果，按繼續播放供品後續及睡前對話，再進入夢境。
3. DAY2、DAY3 起床後，三條路線都直接播放前一晚擲筊決定的現實劇情。之後播放共同事件的供品前對話。DAY2 在第 19 列後選供品，第 20 或 25 列後擲筊。DAY3 在第 49 列後選供品，第 53 或 67 列後擲筊。
4. 當晚的結果決定夢境，以及 DAY3 睡前對話。正向進白線，負向進黑線。愛慾線 DAY2 夢境的牛奶糖對話與 DAY3 現實的回憶會參照 DAY2 現實是否走白線。
5. 三條路線最後一晚夢醒直接進結局。正向次數過半進白天鵝結局，否則進黑天鵝結局。正式結局最後一段對白讀完後淡入黑幕，右下角靠右分兩行顯示路線與天鵝結局、腳本指定的 END 類型（去掉兩側破折號），確認後回標題。下次開始時清空紀錄及奇蹟。

core/game_manager.gd 集中管理狀態與階段，正向與負向結果的次數分別用 history.count("positive") 和 history.count("negative") 取得。core/divination.gd 獨立擲筊，可設定 rng.seed 重播亂數。scenes/main.gd 串接畫面訊號和資料。narrative/narrative_loader.gd 啟動時驗證離線內容。資料規格見 [DATA_FORMAT.md](DATA_FORMAT.md)。

擲筊結果 positive 與 negative 分別代表白線與黑線。供品與結局仍使用 good 和 bad。

## 機率偏移條

新遊戲的基準為 50。偏移條左白右黑，無數字。良好供品加點，不良供品減點。以下三個數值都從選擇前的基準獨立計算，限制在 0 到 100。

- 滑鼠移入時預覽基準 ±10，移開即復原。
- 選定時鎖定正向機率為基準 ±20 個百分點，負向機率為其補數。偏移條移至正向機率，從獻上供品的對話到擲筊期間持續顯示，停在該處。
- 擲筊時依鎖定機率抽樣一次，記錄結果並將基準更新為原基準 ±10。筊杯落定後，偏移條停在本次正向機率，隔天選供品時才顯示新基準。結果與除錯指定都不影響基準。

例如第一天選良好供品，預覽 60，正向機率 70%，新基準 60。第二天改選不良供品，預覽 50，正向機率 40%，新基準 50。

## 暫定參數

在 Inspector 開啟 config/game_config.tres，修改並儲存，重新執行。預設值在 config/game_config.gd。

| 欄位 | 預設 | 用途 |
| --- | --- | --- |
| total_days | 3 | 可設 1 到 5 天 |
| initial_baseline | 50 | 新遊戲的基準 |
| hover_offset | 10 | 滑鼠預覽幅度 |
| offering_probability_offset | 20 | 當次正向機率偏移量 |
| permanent_baseline_delta | 10 | 每次擲筊後的基準變化量 |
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

測試交替指定正向與負向結果，以一票差距覆蓋三天與五天的所有結局，並使用固定種子檢查鎖定機率的抽樣分布與跨日累積效果。Web 需安裝同版匯出範本，瀏覽 http://127.0.0.1:8096/ 。桌面與 Web 共用 GenWanMin2 TW Regular（SIL OFL 1.1）。Web 僅打包 Regular 和授權檔。若使用其他字重，請同步更新 export_presets.cfg 的排除清單。

既有 LocalizationSync 位於 Git 忽略的 addons 目錄，乾淨簽出時編輯器可能警告並停用它。離線遊戲及測試不需此外掛。

## 對話與夢境背景

財慾 DAY2 夢境的白線與黑線從第二句睜眼起使用彩券行（lottery_shop.png）。將「財慾線_DAY2夢境」分頁匯出為同名 CSV 後，執行 `python3 tools/import_wealth_dream.py <CSV所在目錄> --godot <Godot執行檔>`，只更新 data/dreams.json 的財慾第二天夢境。匯入「財慾線_DAY3夢境」時加上 `--day 3`。第三晚依當晚結果播放白線（神明廳）或黑線（豪宅，使用「豪華房間.png」匯入的 mansion.png）。

對話中更換背景或 CG 時，舊圖與新圖交叉淡化，沿用 narrative 的 fade_duration（預設 0.6 秒）。同圖不重播，進出夢境沿用黑幕。愛慾 D2 黑線全段使用 dream_d2_lust_negative.png。權慾 D3 白線在 power_dream_3_positive_22 淡至白幕並隱藏立繪，維持至切入 CG。從「喂……」（power_dream_3_positive_27）起至夢境結束使用 dream_d3_power_positive.png。

三條路線的黑白幕蓋住背景和立繪，對話仍可閱讀。可在 narrative 場景的 curtain 調整短白幕（0.15 秒）、緩慢白幕（1.2 秒）、黑幕（1.5 秒）與震動（0.2 秒、8 px）。一般恢復背景沿用 fade_duration。暗紅遮罩只影響背景。

| 段落 | 演出 |
| --- | --- |
| 愛慾 D3 夢境白線 | 第 04 句「咚！」公園震動，第 13 句「喀啦。」轉白，第 15 句恢復。 |
| 愛慾 D3 夢境黑線 | 分支第 07 句起暗紅，第 10 句轉白，第 11 句恢復暗紅公園，第 15 句羽翼包覆時轉黑至夢醒。 |
| 愛慾黑結局 | 第 06 句暗紅，第 07 句轉黑，第 08 句恢復房間並保留 30% 暗紅，第 18 句轉黑。 |
| 財慾 D3 夢境白線 | 第 10 句「他不是不想見我」淡至白幕，第 13 句恢復。 |
| 財慾 D3 夢境黑線 | 第 03 句換上禮服時轉白，第 05 句誓約之吻轉黑，第 06 句全黑。 |
| 財慾黑結局 | 從「漆黑之中」到結局字幕維持黑幕。 |
| 權慾 D2 夢境共通 | 第 08 句祈禱時泛白（miracle_alpha 預設 70%），第 09 句腳趾抽動時淡出，第 10 句站起時恢復原色。 |
| 權慾 D3 夢境白線 | 第 10 句認出故人時快速轉白，第 11 句回憶維持白幕，第 12 句恢復房間。第 33 句「我會……找到你……」起 CG 緩慢淡至白幕。 |
| 權慾 D3 夢境黑線 | 第 07 句威脅起暗紅，第 12 句加深至 85% 並輕震，第 13 句大笑時減至 30%。第 20 句魔神消失時淡至黑幕，第 21 句全黑。 |
| 權慾白結局 | 分支第 03 句儀式染紅，第 04 句震動轉白，第 05 句「啊！好久不見……」用 white_duration 淡出白幕。第 16 句握手時再度轉白，第 17 句全白，接原有結局字幕。 |

權慾 D2 夢境黑線從「轟隆──！！！」（power_dream_2_negative_11）同步雷聲震動和白閃，白閃退去後露出與黑結局相同的暗紅遮罩，在「我若無其事地將羽毛收回懷中。」（power_dream_2_negative_16）出現時開始淡出，沿用 fade_duration（預設 0.6 秒）。

權慾白、黑結局共用的前兩句旁白使用黑幕並隱藏立繪，第三句起顯示各分支背景。權慾黑結局從 power_ending_negative_05 時短暫震動，並在神殿背景疊上暗紅濾鏡（narrative 的 temple_shadow）。「……」（power_ending_negative_09）起切至黑幕並隱藏立繪，保留對話文字直到結局字幕。

D1 三條路線全程使用 CG。權慾使用 assets/backgrounds/dream_d1_power_cg.png（原圖「權慾夢境1.png」），原有 dream_d1_power.png 保留為一般神殿背景。對話與後續夢境依 scene 套用神殿、公園、主角房間（含女主房間）、餐廳（高級餐廳）與電影院。電影院預設為售票大廳，lust_reality_3_negative_20 至 _22 使用影廳。未指定圖片的場景沿用預設背景，D2 起未對應的夢境使用白幕。原圖由團隊提供，作者及授權待確認。

除錯版本開啟 `config/game_config.tres` 的 `debug_enabled` 後，可在右上角按 Debug，依路線選 Day 1（請求供品對話）、Day 2 或 Day 3（選供品），也可直接播放好結局或壞結局。跳轉會清除當局進度、祭壇物件及指定結果，機率回到初始值。略過的天數從正向開始交替補入正負結果，直接看結局則使用全正向或全負向紀錄。
