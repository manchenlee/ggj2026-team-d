# Navy UI

Artwork by [空想曲線 (KUUSOU-KYOKUSEN)](https://kopacurve.blog.fc2.com/).
See the [material terms](https://kopacurve.blog.fc2.com/blog-entry-394.html).
Keep the original archive and extracted artwork out of Git.

From the project root, run the following with your own copy of Navy Append v106.

```sh
python3 tools/import_navy.py /path/to/gameUIset_12_01_navy_append_v106-20261219T064512Z-1-001.zip
godot --headless --import
```

Run the main scene or export Web after importing with Godot 4.6.2. The installer
copies the seamless pattern, log panel, message frame and page indicator into
`assets/ui/navy/` unchanged. The page indicator is unused. Builds made
without the pack use default controls. For a release, verify the pattern on
the title screen and the speaker above the divider in the prologue.

During dialogue, the background covers the 16:9 canvas and may crop at the
edges. Lines without background art show the default pattern. Portraits keep
their proportions behind the full-width bottom dialogue panel. Long lines
scroll independently. Click anywhere to advance unless a choice is pending.

The altar uses the same full-screen pattern for offerings, divination and
miracles. To use dedicated artwork, assign a texture to the background node
in `scenes/altar.tscn`. It covers the canvas while keeping its aspect ratio.
