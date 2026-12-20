# 音訊

在 Godot 的 Audio 面板調整 `default_bus_layout.tres`。BGM 和 SFX 分別控制音樂與音效，兩者都輸出到 Master。
主場景的 `bgm` 使用 AudioStreamPlayer 和 Stream 播放模式。新增配樂時，先轉成 OGG Vorbis，放入 `assets/audio/bgm/`，在 Import 面板設定 Loop，再更新 `scenes/main.gd` 的曲目與播放時機。新增音效時，將對應場景的 AudioStreamPlayer 指向 SFX。

開始遊戲時淡入，回標題時淡出至靜音。換曲時舊曲與新曲同步交叉淡化，預設 0.8 秒，可在主場景根節點的 Music Fade Duration 調整。快速切回仍在淡出的曲目時，從原播放位置恢復音量。開始遊戲後依階段選曲，同曲跨階段連續播放。回憶與危機依 scenes/main.gd 的 MUSIC_CUES 對白 ID 切入，持續到下一個切換點或階段結束。

| 資料夾與時機 | 原始 MP3 | OGG 檔名 |
| --- | --- | --- |
| A 日常，序章開場、夢醒、現實、奇蹟、擲筊後對話及睡前 | 朝の町並み.mp3 | asa_no_machinami.ogg |
| B 擲筊，序章擲筊起延續至首日擲筊結果；每日筊杯開口請求供品後，選供品、獻供品至擲筊結果連續播放 | dark slow to beat.mp3 | dark_slow_to_beat.ogg |
| C 愛慾，各晚夢境與結局 | Shallow_Night_Blue.mp3 | shallow_night_blue.ogg |
| D 財慾，各晚夢境與結局 | 夢のような時間.mp3 | yume_no_youna_jikan.ogg |
| E 權慾，各晚夢境與結局 | BGM_-_070_-__Noel.mp3 | noel.ogg |
| F 回憶，愛慾 D3 白線拿起葉子與夢中脫險後、權慾 D3 白線夢中認出故人後持續至夢境結束 | 優しい呼吸で(Breath,tenderly).mp3 | breath_tenderly.ogg |
| G 危機，愛慾 D3 夢中扭打 | Rise_of_Will.mp3 | rise_of_will.ogg |
| G 危機，序章燒掉與吃掉分支、權慾黑線 D2 雷鳴、D3 警告與黑天鵝結局巨影出現 | 徹夜明けのイライラ気分.mp3 | tetsuya_ake_no_iraira_kibun.ogg |

八首皆由團隊提供，以 FFmpeg libvorbis 品質 5 轉檔。作者標籤分別為 Noel 的 Sound Of Incense、優しい呼吸で的蒲鉾さちこ、徹夜明けのイライラ気分的荒木パカ。其餘作者與八首授權條件待確認。
