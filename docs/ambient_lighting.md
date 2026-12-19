# 燭光使用指南

正式場景已設定完成，兩個場景的標記與燈光開關各自獨立。請直接開啟要編輯的場景，切換到「2D」。

| 畫面 | 場景檔 | 在場景樹選取 |
| --- | --- | --- |
| 供品、擲筊、神蹟 | `scenes/altar.tscn` | `altar → environment → background → ambient_lighting → candle_positions` |
| 序章、夢境、結局 | `scenes/narrative.tscn` | `narrative → environment → background → ambient_lighting → candle_positions` |

1. 選取上表的 `candle_positions`，按「＋」搜尋並新增 `Marker2D`。
2. 把十字中心拖到火焰上。複製標記並移動即可增加燭光，刪除標記即可移除。
3. 選取上一層 `ambient_lighting`，勾選 **Lighting Enabled** 即可預覽。視需要調整下表選項，完成後儲存場景。遊戲執行時會自動播放動態燭光。

可開啟 `tests/lighting_demo.tscn` 參考四支蠟燭的效果。範例不會打包進正式遊戲。

| 檢視器選項 | 用途 |
| --- | --- |
| Lighting Enabled | 關閉可還原原圖。刪除所有標記仍會保留環境色。 |
| Ambient Color | 選擇背景環境色。 |
| Ambient Strength | 環境色強度，預設 50%。往左拖至 0% 可還原背景原色，往右拖至 100% 可套用完整環境色。燭光仍會亮。 |
| Light Color、Light Radius | 調整光色與光暈半徑，預設半徑為 320 像素。 |
| Base Energy、Energy Variation | 調整基礎亮度與明暗變化幅度。 |
| Flicker Speed、Sway Amount | 調整閃動速度與光心移動幅度。 |
| Editor Preview、Editor Animated Preview | 預設顯示靜態光。勾選後者可預覽動態，遊戲執行時會自動播放。 |

## Integration

The main screen tiles its menu pattern on layer -2. Each gameplay screen has its own environment on layer -1, with one lighting instance under the full-rect background. The environment follows the screen's visibility. All interactive controls and portraits stay on the default canvas. Keep the lighting instance at the background origin with identity transform.

The narrative screen reuses one marker layout across all dialogue backgrounds. Review the layout if new background artwork is introduced.

Markers use the 1920 × 1080 design layout. The component accounts for centered cropping in Keep Aspect Covered and resizing in Scale when directly under a TextureRect. Other modes use ordinary inherited transforms. The editor markers themselves stay in design coordinates when the rectangle is resized. Use a separate marker layout for different artwork. The light radius and sway are local pixels before parent scaling.

Run `godot --headless -s tests/lighting_test.gd` for regression checks. For an editor check, add, drag, duplicate and delete a marker, change radius and toggle animated preview. Save and reopen the scene. Check that only the authored markers persist, the light count matches, and disabling lighting restores the image while the UI stays unchanged.
