# 對話立繪

在 scenes/dialogue_portrait.tscn 的 deity 節點調整循環速度，預設每秒 6 格。神的圖集橫排三格，每格 824 × 474，等比例置中適配畫面。竹馬使用 1920 × 1080 靜圖。

| 劇本發話者 | 團隊提供的原圖 | assets/portraits/ |
| --- | --- | --- |
| 黑天額魔神、邪神 | 神_spritesheet_3f.png | deity_sheet.png |
| 青梅竹馬 | 竹馬.png | childhood_friend.png |

作者及授權資訊待團隊補充。

每段對話重新判定立繪。女主「我」回話時延續上一張，旁白、其他角色、筊杯與「？？？」清除立繪。序章保留原本的手與筊杯演出。劇本明確指定的 portrait 圖片優先。

執行 `godot --headless -s tests/portrait_test.gd` 檢查角色切換和動畫。
