# 音訊

在 Godot 的 Audio 面板調整 `default_bus_layout.tres`。BGM 和 SFX 分別控制音樂與音效，兩者都輸出到 Master。
主場景的 `bgm` 使用 AudioStreamPlayer 和 Stream 播放模式。新增配樂時，先轉成 OGG Vorbis，放入 `assets/audio/bgm/`，在 Import 面板設定 Loop，再更新 `scenes/main.gd` 的曲目與播放時機。新增音效時，將對應場景的 AudioStreamPlayer 指向 SFX。

| 時機 | 原始 MP3 | OGG 檔名 |
| --- | --- | --- |
| Day 1 愛夢境 | Shallow_Night_Blue.mp3 | shallow_night_blue.ogg |
| Day 1 財夢境 | 夢のような時間.mp3 | yume_no_youna_jikan.ogg |
| Day 1 權夢境 | BGM_-_070_-__Noel.mp3 | noel.ogg |
| Day 1 夢醒顯示奇蹟至 Day 2 入夢前 | 朝の町並み.mp3 | asa_no_machinami.ogg |

四首皆由團隊提供，以 FFmpeg libvorbis 品質 5 轉檔。Noel 的作者標籤為 Sound Of Incense。其餘作者與四首的授權條件待確認。
