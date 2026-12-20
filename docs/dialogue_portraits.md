# 對話立繪

在 scenes/dialogue_portrait.tscn 的 deity 節點調整循環速度，預設每秒 6 格。神的圖集橫排三格，每格 824 × 474，顯示上方 824 × 462 的區域以去除底部透明留白，等比例放大貼齊畫面下緣。竹馬使用 1920 × 1080 靜圖。

| 劇本發話者 | 團隊提供的原圖 | assets/portraits/ |
| --- | --- | --- |
| 黑天額魔神、邪神、財慾 D2 黑線彩券行老闆 | 神_spritesheet_3f.png | deity_sheet.png |
| 青梅竹馬、服務生、祭司？、執事、財慾 D2 白線彩券行老闆 | 竹馬.png | childhood_friend.png |

作者及授權資訊待團隊補充。

每段對話重新判定立繪。女主「我」回話時延續上一張，旁白、其他角色、筊杯與「？？？」清除立繪。序章保留原本的手與筊杯演出。權慾 D1 的祭司旁白（day_one_power_priest）對應竹馬，播放 CG 時隱藏。一般對話優先使用劇本指定的 portrait 圖片。

scenes/narrative.gd 的 DREAM_ART_CUES 以台詞 ID 指定 CG 起點，持續到夢境結束。CG 取代背景並隱藏所有立繪。D1 三條路線與 D2 愛慾黑線全段使用 CG，D3 權慾白線從 power_dream_3_positive_27 開始使用 CG。其他場景的神殿與 D2 財慾彩券行是一般背景。

愛慾 D3 夢境依台詞 ID 補上動作旁白的立繪。白線認出竹馬後顯示原圖，魔神撲擊、胸前露出筊杯與伸手搶奪時切到魔神動畫。黑線看不清臉的竹馬使用黑色剪影，碎裂後移除，吞光與擁抱時顯示魔神動畫。

執行 `godot --headless -s tests/portrait_test.gd` 檢查角色切換和動畫。

Web 匯出後，使用 `godot --headless --main-pack "$PWD/dist/index.pck" -s "$PWD/tests/portrait_test.gd"` 檢查三條路線的立繪尺寸。請在 narrative.tscn 保留 portrait 實例的全畫面錨點，避免匯出後立繪縮成 0 × 0，動畫仍在換格卻無法顯示。
