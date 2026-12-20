"""Import the DAY2_起床 worksheet from a read-only CSV export."""
import argparse
import csv
import json

from import_prologue import ROOT, sync_catalog

ROOM = """opening sunlight morning blanket footsteps dream memory happiness bell
    chime visitor surprise believer growth answer""".split()
ALTAR = "door crowd invitation reply prayer wish gratitude devotion mural".split()


def parse(rows):
    if next(rows, [])[:4] != ["角色", "對話", "場景", "流程演出"]:
        raise ValueError("Expected DAY2_起床 columns A:D")
    records = [row for row in rows if any(row)]
    names = ROOM + ALTAR
    if len(records) != len(names) or len(set(names)) != len(names):
        raise ValueError(f"Expected {len(names)} unique DAY2 wake lines, got {len(records)}")
    lines = []
    for name, row in zip(names, records):
        speaker, text, scene, cue, note = (row + [""] * 5)[:5]
        if not text.strip() or scene != ("主角房間" if name in ROOM else "神明廳"):
            raise ValueError(f"DAY2 wake/{name}: missing text or unexpected scene {scene}")
        line = dict(id=f"day_two_wake_{name}", text=text, scene=scene,
                    speaker="" if speaker == "旁白" else speaker, cue=cue)
        if note:
            line["note"] = note
        lines.append(line)
    return lines


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv")
    parser.add_argument("--godot", default="godot")
    args = parser.parse_args()
    with open(args.csv, encoding="utf-8-sig", newline="") as source:
        dialogue = parse(csv.reader(source))
    strings = {line["id"]: line["text"] for line in dialogue}
    catalog = sync_catalog(strings, args.godot, "day_two_wake")
    for line in dialogue:
        line["text"] = catalog[line["id"]]
    output = ROOT / "data/day_two_wake.json"
    temp = output.with_suffix(".tmp")
    temp.write_text(json.dumps({"dialogue": dialogue}, ensure_ascii=False, indent=2) + "\n",
                    encoding="utf-8")
    temp.replace(output)
