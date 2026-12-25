# 音訊

在 Godot 的 Audio 面板調整 `default_bus_layout.tres`。BGM 和 SFX 分別控制音樂與音效，兩者都輸出到 Master。
主場景的 `bgm` 使用 AudioStreamPlayer 和 Stream 播放模式。新增配樂時，先轉成 OGG Vorbis，放入 `assets/audio/bgm/`，在 Import 面板設定 Loop，再更新 `scenes/main.gd` 的曲目與播放時機。新增音效時，將對應場景的 AudioStreamPlayer 指向 SFX。

標題畫面循環播放《暗澹》，開始遊戲時切換至日常曲，返回標題時切回《暗澹》。換曲時舊曲與新曲同步交叉淡化，預設 0.8 秒，可在主場景根節點的 Music Fade Duration 調整。快速切回仍在淡出的曲目時，從原播放位置恢復音量。開始遊戲後依階段選曲，同曲跨階段連續播放。回憶與危機依 scenes/main.gd 的 MUSIC_CUES 對白 ID 切入，持續到下一個切換點或階段結束。

| 資料夾與時機 | 原始 MP3 | OGG 檔名 |
| --- | --- | --- |
| 標題畫面 | 暗澹.mp3 | antan.ogg |
| A 日常，序章開場、夢醒、現實、奇蹟、擲筊後對話及睡前 | 朝の町並み.mp3 | asa_no_machinami.ogg |
| B 擲筊，序章擲筊起延續至首日擲筊結果；每日筊杯開口請求供品後，選供品、獻供品至擲筊結果連續播放 | dark slow to beat.mp3 | dark_slow_to_beat.ogg |
| C 愛慾，各晚夢境與結局 | Shallow_Night_Blue.mp3 | shallow_night_blue.ogg |
| D 財慾，各晚夢境與結局 | 夢のような時間.mp3 | yume_no_youna_jikan.ogg |
| E 權慾，各晚夢境與結局 | BGM_-_070_-__Noel.mp3 | noel.ogg |
| F 回憶，愛慾 D3 白線拿起葉子與夢中脫險後、權慾 D3 白線夢中認出故人後持續至夢境結束 | 優しい呼吸で(Breath,tenderly).mp3 | breath_tenderly.ogg |
| G 危機，愛慾 D3 夢中扭打 | Rise_of_Will.mp3 | rise_of_will.ogg |
| G 危機，序章燒掉與吃掉分支、權慾黑線 D2 雷鳴、D3 警告與黑天鵝結局巨影出現 | 徹夜明けのイライラ気分.mp3 | tetsuya_ake_no_iraira_kibun.ogg |

九首皆由團隊提供，以 FFmpeg libvorbis 品質 5 轉檔。作者標籤分別為 Noel 的 Sound Of Incense、優しい呼吸で的蒲鉾さちこ、徹夜明けのイライラ気分的荒木パカ。其餘作者與九首授權條件待確認。

## 短音效

團隊提供的 `スタジアムの歓声1.mp3` 以原音訊匯入為 `crowd_cheer.mp3`，作者與授權待確認。

- 權慾 DAY1 第一聲「──教主大人！」、連喊三聲「教主大人」和齊喊「偉大！！！」時各播放一次，後續旁白不重播。
- 權慾 DAY2 夢境白線第 03 句信徒齊喊「偉大」時播放，第 04 句「我笑盈盈地接受眾人的歡呼」讓前一句的歡呼聲自然播完，不重播。黑線第 02、07、09 句呼喊教主時播放，第 11 句由雷聲接替，第 18 句信徒相信教主的解釋後再次歡呼。
- 權慾黑結局在信徒呼喊「教主大人」（`power_ending_negative_03`）和「好！」「神明大人！！」「神明大人偉大！！！」（`power_ending_negative_04b`）時各播放一次歡呼。黑影籠罩神殿（`power_ending_negative_05`）時播放雷聲。「……」（`power_ending_negative_09`）切黑幕時立即停止所有 BGM 和音效，不淡出。後續旁白與結局字幕保持靜音，回標題後恢復標題曲。
- 財慾 DAY3 黑線現實信徒掏錢時播放。

主場景的 `sfx` 使用 SFX 匯流排，預設 0 dB。主場景的 `bgm` 預設 -8 dB，危機曲另由 `THREAT_TRIM_DB` 降低 6 dB，讓雷聲在換曲時仍能聽清楚。音效整體音量可調整該節點的 Volume dB，單檔補償見 `scenes/sound_effects.gd` 的 `TRIM_DB`。選供品播放一次確認音，擲筊結果出現時播放落地聲。劇情依 `LINE_CUES` 的對白 ID 觸發。新音效會取代上一個，普通換句不出聲，回標題停止。

原檔來自團隊提供的 `drive-download-20261220T071915Z-1-001.zip`，僅取下列 MP3，保留原音訊。個別作者、授權及署名要求待確認。

| 壓縮檔分類 | 原檔名 | 遊戲檔名 |
| --- | --- | --- |
| UI音效/2.確認與選供品 | `決定ボタンを押す48.mp3` | confirm.mp3 |
| 劇情音效/1.筊杯落地 | `toss  jiaobei.mp3` | jiaobei.mp3 |
| 劇情音效/10.糖紙摩擦 | `お菓子の袋を開ける.mp3` | wrapper.mp3 |
| 劇情音效/11.鐵盒開蓋 | `40109345_vintage-35mm-metal-film-can-open-01.mp3` | tin_lid.mp3 |
| 劇情音效/12.翅膀拍擊與黑羽掃掠 | `flap1.mp3` | wing.mp3 |
| 劇情音效/13.靈魂碎開 | `ガラスが割れる3.mp3` | shatter.mp3 |
| 劇情音效/14.紅包與付款提示 | `金額表示.mp3` | payment.mp3 |
| 劇情音效/2.筊杯碎裂 | `木の板を折る.mp3` | wood_break.mp3 |
| 劇情音效/3.公寓門鈴 | `ドアチャイム1.mp3` | doorbell.mp3 |
| 劇情音效/4.溜滑梯金屬聲 | `金属.mp3` | metal.mp3 |
| 劇情音效/6.雷劈 | `雷魔法4.mp3` | thunder.mp3 |

權慾 DAY2 早上「突然，祭壇上的 xphone 響了。」（`power_reality_2_intro_01`）播放一次 `phone_ring.mp3`。原檔為團隊提供的 `40183959_telephone-ring-single-02.mp3`，作者與授權待確認。

## 2026-12-25 ????

???? drive-download-20261225T073541Z-1-001.zip???? UI ???????????????????????????????????????? FFmpeg ??????

- light.mp3 ? 劇情音效/18.封印與儀式/ステータス上昇魔法2.mp3
- pour.mp3 ? 劇情音效/22.倒酒、拉椅與餐具（含愛慾黑結局）/グラスに水を注ぐ.mp3
- advance.mp3 ? UI音效/1.對話下一句/決定ボタンを押す42.mp3
- cancel.mp3 ? UI音效/5.返回與關閉選單/キャンセル9.mp3
- seal.mp3 ? 劇情音效/18.封印與儀式/HP吸収魔法1.mp3
- chair.mp3 ? 劇情音效/22.倒酒、拉椅與餐具（含愛慾黑結局）/椅子に座る3.mp3
- bells.mp3 ? 劇情音效/25.教堂鐘聲/教会の鐘2.mp3????
- crack.mp3 ? 劇情音效/13.靈魂碎開/ガラスにヒビが入る.mp3
- fire.mp3 ? 劇情音效/26.蠟燭燃燒/39138433_fire-crackling-01.mp3????
- murmur.mp3 ? 劇情音效/5.群眾歡呼/スタジアムのざわめき.mp3????
- steps.mp3 ? 劇情音效/9.樓梯腳步/アスファルトの上を歩く1.mp3????
- page.mp3 ? 劇情音效/24.掛號信拆封與遺囑翻頁/magazine1.mp3
- heal.mp3 ? 劇情音效/18.封印與儀式/回復魔法2.mp3
- static.mp3 ? 劇情音效/16.夢境突然消音與短電視雜訊/38902349_antique-tube-radio-being-tuned-01.mp3????
- faucet.mp3 ? 劇情音效/19.水龍頭與潑水/洗面所の水道.mp3????
- envelope.mp3 ? 劇情音效/24.掛號信拆封與遺囑翻頁/tearing_papers1.mp3
- sweep.mp3 ? 劇情音效/12.翅膀拍擊與黑羽掃掠/衣擦れ2.mp3
- candle.mp3 ? 劇情音效/26.蠟燭燃燒/candle fire.mp3????
- ritual.mp3 ? 劇情音效/18.封印與儀式/魔法陣を展開.mp3
- bowl.mp3 ? 劇情音效/7.供品放下/茶碗を置く.mp3
- grill.mp3 ? 劇情音效/8.火與煎烤/pan_fry_bacon.mp3????
