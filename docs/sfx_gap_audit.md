# 音效補件與觸發位置

依 2026-12-25 的 `drive-download-20261225T073541Z-1-001.zip`、專案本機劇情及遊玩程式比對。47 支 MP3 中，13 支 SHA-256 與專案相同且已接入，34 支未匯入，包含同類備選。另有 6 個空資料夾。下表的編號對應 ZIP，選音依檔名初判，尚未試聽。

劇情位置為 `scenes/sound_effects.gd` 的 `LINE_CUES` 可用的對白 ID。D1 讀 `data/day_one.json`，D2 起床讀 `data/day_two_wake.json`，財慾 D2、D3 夢境讀 `data/dreams.json`，其餘後續劇情及結局讀 `data/later_days.json`。序章讀 `data/prologue.json`。下列是補件建議，未更動播放行為。

## 一、現有檔案可直接補點

| 音效 | 建議觸發位置 | 注意事項 |
|---|---|---|
| 14 付款 payment | `day_one_wealth_payment` 刷卡機嗶聲 | D2 兩線付款已接。紅包出現 `wealth_reality_2_intro_01`、D3 匯款 `wealth_reality_3_positive_02` 可選用提示音 |
| 4 金屬 metal | `lust_dream_3_positive_04` 肩撞滑梯後的「咚！」 | `lust_dream_3_positive_12` 已播筊杯碎裂。若要拆成兩拍，可在這句播金屬，原碎裂移至 `lust_dream_3_positive_13`「喀啦」，避免重播 |
| 12 翅膀 wing | `lust_dream_3_intro_03` 展翅掀葉、`lust_dream_3_positive_10` 揮翅 | 白線 02、黑線 03 的直接拍擊已接。輕掃可改用下表衣擦聲 |
| 6 雷 thunder | `power_dream_2_negative_14` 遠方低雷，建議降低音量 | 11 已有近雷，12 配旗桿折斷即可 |

## 二、ZIP 有候選音檔，尚未接入

| 分類與候選檔名（省略 .mp3） | 建議位置與時機 |
|---|---|
| 7 茶碗を置く | D2、D3 的 `day_2_good_before_01`、`day_2_bad_before_01`、`day_3_good_before_01`、`day_3_bad_before_01` 端上供品。D1 的 `day_one_good_chocolate`、`day_one_bad_chips` 是包裝零食，可輕用已有 wrapper。愛慾 `day_one_lust_waiter` 放水杯、`lust_dream_2_negative_10` 擱碗也可試用茶碗聲 |
| 8 pan_fry_bacon、26 fire-crackling-01 | `prologue_burn_lighter` 點火用柴火聲，`prologue_eat_cook` 下鍋到 `prologue_eat_crispy` 夾起時收掉煎烤聲。愛慾 `day_one_lust_grill` 烤肉滋滋響也可用 |
| 9 アスファルトの上を歩く1 | `day_two_wake_footsteps` 樓下走上來，取短段，最遲在 `day_two_wake_bell` 前停。實際門鈴在下一句已有 |
| 19 洗面所の水道、水ちょろちょろ、水面に浮かび上がる | `day_3_wake_03` 開水龍頭後潑臉。先試聽水花是否合適，下一句停止 |
| 12 衣擦れ2 | `lust_dream_2_negative_10` 翅掃桌面、`lust_dream_3_negative_15` 包覆、`wealth_dream_3_negative_05` 黑羽圍攏。擱碗與掃桌同句可擇一或錯開 |
| 13 ガラスにヒビが入る | `lust_dream_3_negative_07` 裂痕爬上手指。10 已有碎裂，保留兩段層次 |
| 22 グラスに水を注ぐ | `day_one_lust_grill` 斟酒、`lust_dream_2_negative_23` 倒水。前者與烤肉同句，建議錯開 |
| 22 椅子に座る2／3 | `lust_dream_2_negative_13` 拉椅、`lust_reality_3_negative_24` 晚餐重現、`lust_ending_negative_14` 挪椅、`lust_ending_positive_17` 拉到供桌前。試聽是否有椅腳移動聲 |
| 16 antique-tube-radio-being-tuned-01／02 | `day_one_wealth_answer` 名字「■■■」出現時短雜訊，若只能整句觸發可用 `day_one_wealth_static`，兩處擇一。D2 `wealth_dream_2_positive_15`、`wealth_dream_2_negative_13` 突然聽不見，建議短暫壓低或切斷音樂與環境聲，醒來恢復 |
| 24 tearing_papers1、magazine1 | `wealth_dream_3_positive_02` 拆掛號信、`wealth_dream_3_positive_04` 讀遺囑時翻頁。cutting_a_paper 可備選 |
| 25 教会の鐘2 | `wealth_dream_3_negative_03` 換禮服時起，05 誓約之吻轉黑羽時收掉。婚禮氣氛選配，台詞未明寫鐘響 |
| 5 スタジアムのざわめき、21 イベントホール | `day_one_power_crowd` 人潮鼓譟、`power_dream_2_intro_02` 神殿熱鬧、`power_dream_2_intro_13` 眾人驚嘆，15 安靜時停。黑線 `power_dream_2_negative_14` 混亂可再起。已有齊喊歡呼保留 |
| 18 回復魔法2、HP吸収魔法1、ステータス上昇魔法2 | `power_dream_2_intro_09` 雙腿恢復、`power_dream_3_positive_22` 以筊杯刺心封印、`power_dream_3_positive_26` 化光消逝。24 是解釋封印，不必再播 |
| 26 candle fire、18 魔法陣を展開 | `power_ending_positive_03` 燭火與祭品點燃，`power_ending_positive_04` 法陣發光時轉魔法聲。祭壇常駐燭火環境聲屬選配 |
| 20 電子ルーレット系列 | **暫緩**。現稿 `wealth_reality_3_intro_04` 是手機查上期號碼，沒有電視開獎。若要表現懸念，可於 05–06 短轉、07–08 停、10 確認頭獎，不必全放四支 |

## 三、遊玩系統與 UI

| ZIP 分類及狀態 | 觸發點 |
|---|---|
| UI 1 下一句，有 決定ボタンを押す42 | `scenes/narrative.gd` 的 `_input()` 手動確實進下一句時。排除補完打字、恢復對話框、自動、快轉。現行設計普通換句無聲，列為選配 |
| UI 2 確認，已匯入 confirm | 選供品已播。可補 `scenes/title.gd` 的 `_play_exit()`、`scenes/main.gd` 的序章行動與願望選擇、`scenes/altar.gd` 的 proceed。避免重接 offered |
| UI 3、4 天平偏白、偏黑，空資料夾 | `scenes/altar.gd` 的 `_hover_offering()` 預覽方向改變時，或 `render()` 鎖定供品時擇一。good 白、bad 黑，離開回正不播 |
| UI 5 返回，有 キャンセル9 | `scenes/dialogue_controls.gd` 的 close_history、`scenes/narrative.gd` 的 ui_cancel 關歷史、`scenes/credits.gd` 的 `_show_page(false)` 返回。按鈕和 Esc 共用一次即可 |
| UI 6 擲筊結果，空資料夾 | `scenes/sound_effects.gd` 的 `on_game_changed()` 進入 DIVINATION 且 result 非空時已播放 jiaobei。若要正負提示，可接在落地後，無須另補落地聲 |
| UI 7 結局標題，空資料夾 | `scenes/main.gd` 的 `_on_dialogue_completed()` 呼叫 `scenes/black_fade.gd` 的 `show_ending()`，字幕顯示時播。含序章燒掉、吃掉。結局標題已從對白切除，不能靠 LINE_CUES。權慾黑結局 09 起保持靜音 |

## 四、另需找素材或確認替代

| 缺口 | 位置 |
|---|---|
| 劇情 15 空資料夾，劃號、出票 | 財慾 D2 夢境 `wealth_dream_2_positive_01`、`wealth_dream_2_negative_01` 開始圈號，02 同動作不重播。兩線 04 結帳，05 店員開口時可接出票聲 |
| 劇情 23 空資料夾，電影院大廳 | `lust_reality_3_negative_16` 到電影院，20 進入電影中前停。可試以 21 人群底聲替代 |
| 21 有人群，未見專用旗桿斷裂 | `power_dream_2_negative_12` 教旗攔腰折斷，可先試現有 wood_break |
| 22 有倒水、座椅，未見專用餐具聲 | `lust_dream_2_negative_22` 添湯夾菜、`lust_ending_negative_17` 擺叉子。7 的碗聲可代碗盤，金屬叉子另找 |
| 劇本有明確擬聲，ZIP 未見對應檔名 | 肚鳴在 `prologue_intro_stomach`、`prologue_eat_stomach`、`lust_reality_2_positive_01`、`lust_reality_2_positive_08`。心跳在 `lust_reality_3_negative_10`。樓下唱詩與信徒喊聲在 `lust_ending_negative_10`，人群聲只能代背景 |

## 接入時注意

- `scenes/sound_effects.gd` 目前共用單一播放器，新聲會切掉上一個。`scenes/main.gd` 先接 game.offer，再接確認音，因而獻供首句的放碗聲可能馬上被確認音截斷。建議 UI、劇情短音、環境音分開播放，仍送 SFX 匯流排。
- 長音用短片段或明確停止點。快轉、換場、回標題及 `power_ending_negative_09` 應同步清掉新增聲道，權慾黑結局靜音期間也不播換句聲。
- 已接入的 13 支皆有引用。電話、金屬、玻璃破碎等同類備選無須全匯。作者與授權仍需依團隊來源確認。
