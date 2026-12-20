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
The top-right × uses the Navy close, close2 and close3 textures for normal,
hover and pressed states. It hides the dialogue panel and keeps choices
available. Click outside the choices or press confirm to restore the same line.

The altar uses the same full-screen pattern for offerings, divination and
miracles. To use dedicated artwork, assign a texture to the background node
in `scenes/altar.tscn`. It covers the canvas while keeping its aspect ratio.

For enlarged text, use the top inset first, then up to half the line spacing.
Limit the font increase to that budget to preserve the space below line two.

On the lust route, a line whose cue contains 牛奶糖 and 出現, 顯示 or 展示
shows the supplied artwork (`牛奶糖.png`, stored as `assets/props/milk_candy.png`)
in a Navy log panel centered in the space above the dialogue. The panel clears
on the next unmarked line or when dialogue ends. Dialogue text alone never triggers it.
