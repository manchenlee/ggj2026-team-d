# 對話立繪

在 scenes/dialogue_portrait.tscn 的 deity 節點調整循環速度，預設每秒 6 格。神的圖集橫排三格，每格 824 × 474，顯示上方 824 × 462 的區域以去除底部透明留白，等比例放大貼齊畫面下緣。竹馬使用 1920 × 1080 靜圖。

| 劇本發話者 | 團隊提供的原圖 | assets/portraits/ |
| --- | --- | --- |
| 黑天額魔神、邪神、財慾 D2 黑線彩券行老闆 | 神_spritesheet_3f.png | deity_sheet.png |
| 青梅竹馬、服務生、祭司？、執事、財慾 D2 白線彩券行老闆 | 竹馬.png | childhood_friend.png |

作者及授權資訊待團隊補充。

一般對話依發話者切換立繪，女主回話時延續上一張。指定演出以台詞 ID 控制，旁白期間也能維持立繪。序章保留手與筊杯演出。

- 權慾 D1 夢境從 day_one_power_gifts 回神殿，day_one_power_priest 顯示竹馬。
- 權慾 D2 夢境白線 01–03、黑線 01–10 重用眾信徒聽令 CG，之後回神殿。
- 愛慾 D2 夢境白線 17–21、黑線 05–09 顯示魔神。黑線 11 起切入共進晚餐 CG。
- 愛慾 D3 現實黑線 05–13、18–19、25–32 在神明廳、電影院與餐廳顯示魔神。
- 愛慾 D3 夢境由 portrait_duel.gd 控制白線 01–14、黑線 01–10 的雙人動作。duel 節點可調整移動及消散時間。黑線以著色器模糊、提亮、碎裂竹馬，白線扭曲淡出魔神。換句時重建姿勢，離開後恢復全畫面立繪。
- 愛慾白結局 08–09 顯示半透明竹馬。黑結局 01–06 顯示魔神，07 退場，08 起顯示 CG。

執行 `godot --headless -s tests/portrait_test.gd` 檢查角色切換和動畫。

Web 匯出後，使用 `godot --headless --main-pack "$PWD/dist/index.pck" -s "$PWD/tests/portrait_test.gd"` 檢查三條路線的立繪尺寸。請在 narrative.tscn 保留 portrait 實例的全畫面錨點，避免匯出後立繪縮成 0 × 0，動畫仍在換格卻無法顯示。
