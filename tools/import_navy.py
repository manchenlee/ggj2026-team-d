"""Install the prototype's textures from a local Navy bundle archive."""
import argparse
from pathlib import Path
from zipfile import ZipFile

DEST = Path(__file__).resolve().parents[1] / "assets/ui/navy"
FILES = {
    "close.png": "close.png",
    "close2.png": "close_hover.png",
    "close3.png": "close_pressed.png",
    "UIset_12_navy_seamless_pattern.png": "pattern.png",
    "frame_message.png": "frame_message.png",
    "log_panel.png": "log_panel.png",
    "nextpage.png": "nextpage.png",
}

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("archive", type=Path)
args = parser.parse_args()
with ZipFile(args.archive) as archive:
    if any("/textwindow.png" in p for p in archive.namelist()):
        FILES["textwindow.png"] = "textwindow.png"
        FILES["nametag.png"] = "speaker_divider.png"
    textures = {}
    for source, target in FILES.items():
        matches = [p for p in archive.namelist() if p.endswith("/" + source)]
        if len(matches) != 1:
            parser.error(f"Expected one {source} in {args.archive}, found {len(matches)}")
        data = archive.read(matches[0])
        if not data.startswith(b"\x89PNG\r\n\x1a\n"):
            parser.error(f"Invalid PNG in {matches[0]}")
        path = DEST / target
        if path.exists() and path.read_bytes() != data:
            parser.error(f"Refusing to replace different artwork at {path}")
        textures[path] = data

DEST.mkdir(parents=True, exist_ok=True)
for path, data in textures.items():
    if not path.exists():
        path.write_bytes(data)
    print(path)
