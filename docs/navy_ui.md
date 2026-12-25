# Navy UI

Artwork by [空想曲線 (KUUSOU-KYOKUSEN)](https://kopacurve.blog.fc2.com/).
See the [material terms](https://kopacurve.blog.fc2.com/blog-entry-394.html).
Keep the original archive and extracted artwork out of Git.

From the project root, run the following with your own copy of the Navy v102 + Append v106 bundle.

```sh
python3 tools/import_navy.py /path/to/navy_bundle.zip
godot --headless --import
```

Run the main scene or export Web after importing with Godot 4.6.2. The installer
copies the original PNGs unchanged into `assets/ui/navy/`. The full bundle
adds `textwindow.png` and the decorative speaker divider (`nametag.png`).
Speaker names, dialogue, choices and buttons use 40 px text. Speaker names
and dialogue are inset 48 px from both ends of the divider. Narration keeps
the divider and leaves the speaker row blank. Append-only installs retain the older
message frame. Story choices and text buttons use the original `log_panel.png`
with color changes for hover, pressed and disabled states.
Verify that narration preserves the dialogue position and both sets of three choices
stack vertically above the panel.

During dialogue, the background covers the 16:9 canvas and may crop at the
edges. Lines without background art show the default pattern. Portraits keep
their proportions behind the inset bottom dialogue panel. Dialogue starts at the top and fits two lines with 12 px spacing.
Only the first manual line break is retained on screen. Click to advance unless a choice is pending.

The dialogue controls share the right inset of the dialogue text. AUTO waits
for typing to finish before advancing. SKIP only advances lines already read
in this session and stops at the first unread line. Advancing past a line
marks its story ID as read. Returning to the title clears LOG and retains
read IDs until the game closes or the browser reloads. LOG shows this run's
dialogue on a single full-screen mask. Close it with × or Escape.
The top-right × uses the Navy close, close2 and close3 textures for normal,
hover and pressed states. It hides the dialogue panel and keeps choices
available. Click outside the choices or press confirm to restore the same line.

The altar uses the same full-screen pattern for offerings, divination and
miracles. To use dedicated artwork, assign a texture to the background node
in `scenes/altar.tscn`. It covers the canvas while keeping its aspect ratio.

For enlarged text, use the top inset first, then up to half the line spacing.
Limit the font increase to that budget to preserve the space below line two.

The Navy log panel displays supplied props at the center of the full viewport.
Cues containing 出現, 顯示 or 展示 select the artwork by route and item name.

- Lust uses 牛奶糖 (`assets/props/milk_candy.png`).
- Wealth shows 紅包袋 (`assets/props/red_envelope.png`) on Day 2 reality lines
  `wealth_reality_2_intro_02` and `wealth_reality_2_intro_03`. Normal dialogue
  advance reveals 黑卡 (`assets/props/black_card.png`). The shared Day 2 reality
  line `wealth_reality_2_intro_04` cues both the card and the note. Only the
  supplied card artwork is shown.

Three supplied props use stable line IDs because the script has no item cues for them.

| Artwork in `assets/props/` | Reveal |
| --- | --- |
| 舊鐵盒 `old_tin_box.png` | Lust Day 3 positive reality, when the box emerges from the soil |
| 樂透彩券 `lottery_ticket.png` | Wealth Day 2 dream handoff in both branches and Day 3 reality on the altar |
| 遺囑信 `will_letter.png` | Wealth Day 3 positive dream, when the letter is opened |

The panel clears on the next unmarked line or when dialogue ends.
Dialogue text alone never triggers it.

The altar day label uses a warm radial glow and the dialogue speaker divider.
The line follows the label width, with its left ornament outside the viewport.
Both decorations hide with the label during offering dialogue.
