"""Import the first day from four read-only worksheet CSV exports."""
import argparse
import csv
import json
from itertools import islice

from import_prologue import ROOT, sync_catalog

NAMES = {
    "intro": "wish request",
    "good": "chocolate question reply grant silence",
    "bad": "chips question reply grant silence",
    "bedtime": "suspicion trust exhaustion hunger",
    "power": """opening wake crowd surprise voice call chant air ground authority wait
        will echo journey sins witness regret creed praise gifts pottery business
        priest familiar memory closing""",
    "lust": """opening wake grill sleeve offer choice arm joke laughter heat drink coat
        waiter water thanks glance familiar distraction gone pause sip memory closing""",
    "wealth": """opening wake room fountain clothes question fabric card purchase payment
        handbag reply accessories tea unpack zipper habit service past face name
        answer static blur nap door memory closing""",
}


def read(filename, limit=None):
    with open(filename, encoding="utf-8-sig", newline="") as source:
        reader = csv.reader(source)
        if next(reader)[:4] != ["角色", "對話", "場景", "流程演出"]:
            raise ValueError(f"{filename}: unexpected header")
        return [(row + [""] * 4)[:4] for row in islice(reader, limit) if any(row)]


DAY_ONE_CG = {"power": "CG_眾信徒聽令", "lust": "CG_酒池肉林", "wealth": "CG_黑卡隨我刷"}


def section(key, rows, scene):
    names = NAMES[key].split()
    if len(rows) != len(names):
        raise ValueError(f"{key}: expected {len(names)} lines, got {len(rows)}")
    lines = []
    for name, (speaker, text, location, cue) in zip(names, rows):
        # DAY1 sheets use CG labels for the existing runtime scenes.
        if location == DAY_ONE_CG.get(key):
            location = scene
        if location != scene or not text.strip():
            raise ValueError(f"{key}/{name}: missing text or unexpected scene {location}")
        lines.append(dict(id=f"day_one_{key}_{name}", text=text, scene=location,
                          speaker="" if speaker == "旁白" else speaker, cue=cue))
    return {"dialogue": lines}


def import_day(args):
    common = read(args.common, 16)
    if len(common) != 16 or common[0][3].strip() != "DAY1供品":
        raise ValueError("Expected DAY1 common events in rows 2–17")
    if common[12][3].strip() != "DAY1回房間":
        raise ValueError("Expected DAY1回房間 in row 14")
    for start, item in [(2, "巧克力"), (7, "洋芋片")]:
        if item not in common[start][1] or common[start + 4][3].strip() != "DAY1供品結束":
            raise ValueError(f"Check offering branch for {item}")
    story = {
        "intro": section("intro", common[:2], "神明廳"),
        "good": section("good", common[2:7], "神明廳"),
        "bad": section("bad", common[7:12], "神明廳"),
        "bedtime": section("bedtime", common[12:], "神明廳"),
        "power": section("power", read(args.power), "神殿"),
        "lust": section("lust", read(args.lust), "男公關俱樂部"),
        "wealth": section("wealth", read(args.wealth), "豪華房間"),
    }
    lines = [line for entry in story.values() for line in entry["dialogue"]]
    strings = {line["id"]: line["text"] for line in lines}
    if len(strings) != len(lines):
        raise ValueError("Duplicate DAY1 IDs")
    catalog = sync_catalog(strings, args.godot, "day_one")
    for line in lines:
        line["text"] = catalog[line["id"]]
    output = ROOT / "data/day_one.json"
    temp = output.with_suffix(".tmp")
    temp.write_text(json.dumps(story, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for sheet in ("common", "power", "lust", "wealth"):
        parser.add_argument(sheet)
    parser.add_argument("--godot", default="godot")
    import_day(parser.parse_args())
