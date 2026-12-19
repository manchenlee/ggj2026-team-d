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
adds `textwindow.png` for dialogue. Append-only installs retain the older
message frame. All buttons and choices use the original `log_panel.png`
with color changes for hover, pressed and disabled states.
Verify that narration hides the speaker row and both sets of three choices
stack vertically above the panel.

During dialogue, the background covers the 16:9 canvas and may crop at the
edges. Lines without background art show the default pattern. Portraits keep
their proportions behind the inset bottom dialogue panel. Long lines
scroll independently. Click anywhere to advance unless a choice is pending.

The altar uses the same full-screen pattern for offerings, divination and
miracles. To use dedicated artwork, assign a texture to the background node
in `scenes/altar.tscn`. It covers the canvas while keeping its aspect ratio.
