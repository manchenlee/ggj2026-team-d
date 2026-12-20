"""Sync 財慾線 DAY2 or DAY3 dreams into the existing daily dream table."""
import argparse
import json
from pathlib import Path

from import_later_days import ROOT, branch, read, sync_catalog


def day_two(directory):
    # Skip standalone editorial notes.
    rows = (row for row in read(directory, "財慾線_DAY2夢境") if any(row[:4]))
    parts = branch("wealth_dream_2", rows, (5, 15, 14))
    lines = [line for group in parts.values() for line in group]
    if any(line["scene"] != "彩券行" for line in lines[1:]):
        raise ValueError("Check lottery shop scene boundaries")
    return parts


def day_three(directory):
    rows = list(read(directory, "財慾線_DAY3夢境"))
    # Row 17 is a speaker-only spacer between the two branches.
    if rows[15:16] == [["我", "", "", "", ""]]:
        del rows[15]
    parts = branch("wealth_dream_3", rows, (0, 15, 6))
    for line in parts["positive"]:
        if line["scene"] == "神明廳":
            line["background"] = "res://assets/backgrounds/altar_background.png"
    return parts


def import_dream(directory, godot, day=2):
    parts = day_two(directory) if day == 2 else day_three(directory)
    lines = [line for group in parts.values() for line in group]
    strings = {line["id"]: line["text"] for line in lines}
    if len(strings) != len(lines):
        raise ValueError("Duplicate dream IDs")
    catalog = sync_catalog(strings, godot, f"wealth_dream_{day}")
    for line in lines:
        line["text"] = catalog[line["id"]]
    output = ROOT / "data/dreams.json"
    dreams = json.loads(output.read_text(encoding="utf-8"))
    for result in ("positive", "negative"):
        dreams["wealth"][str(day)][result]["dialogue"] = parts["intro"] + parts[result]
    temp = output.with_suffix(".tmp")
    temp.write_text(json.dumps(dreams, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--day", type=int, choices=(2, 3), default=2)
    args = parser.parse_args()
    import_dream(args.directory, args.godot, args.day)
