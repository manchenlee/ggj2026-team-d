"""Sync 財慾線_DAY2夢境 into the existing daily dream table."""
import argparse
import json
from pathlib import Path

from import_later_days import ROOT, branch, read, sync_catalog


def marked_rows(directory):
    for row in read(directory, "財慾線_DAY2夢境"):
        if not any(row[:4]):  # Ignore standalone editorial notes.
            continue
        if row[3] in ("【白線】", "【黑線】"):
            # This sheet marks the first spoken line instead of a separate heading.
            yield ["", row[3][1:-1], "", "", ""]
        yield row


def import_dream(directory, godot):
    parts = branch("wealth_dream_2", marked_rows(directory), (5, 15, 14))
    lines = [line for group in parts.values() for line in group]
    if any(line["scene"] != "彩券行" for line in lines[1:]):
        raise ValueError("Check lottery shop scene boundaries")
    strings = {line["id"]: line["text"] for line in lines}
    if len(strings) != len(lines):
        raise ValueError("Duplicate dream IDs")
    catalog = sync_catalog(strings, godot, "wealth_dream_2")
    for line in lines:
        line["text"] = catalog[line["id"]]
    output = ROOT / "data/dreams.json"
    dreams = json.loads(output.read_text(encoding="utf-8"))
    for result in ("positive", "negative"):
        dreams["wealth"]["2"][result]["dialogue"] = parts["intro"] + parts[result]
    temp = output.with_suffix(".tmp")
    temp.write_text(json.dumps(dreams, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--godot", default="godot")
    args = parser.parse_args()
    import_dream(args.directory, args.godot)
