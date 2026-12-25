"""Sync common DAY2–3 events and the available route sheets via LocalizationSync."""
import argparse
import csv
import json
from pathlib import Path

from import_prologue import ROOT, sync_catalog

# Counts per route (lust, power, wealth): shared intro, white, black.
# Wealth DAY2 and DAY3 dreams use import_wealth_dream.py and the daily dream table.
SHEETS = {
    "reality_2": ("DAY2現實", (0, 16, 16), (9, 10, 9), (10, 11, 13)),
    "dream_2": ("DAY2夢境", (0, 23, 25), (15, 21, 20)),
    "reality_3": ("DAY3現實", (0, 29, 33), (0, 22, 26), (11, 2, 7)),
    "dream_3": ("DAY3夢境", (5, 30, 19), (2, 37, 21)),
    "ending": ("DAY4結局", (0, 19, 19), (2, 18, 23), (0, 8, 8)),
}
CONDITIONS = {"if DAY2現實_白 =1": "positive", "if DAY2現實_白 =0": "negative"}


def read(directory, title):
    with (directory / (title + ".csv")).open(encoding="utf-8-sig", newline="") as f:
        rows = csv.reader(f)
        if next(rows, [])[:4] != ["角色", "對話", "場景", "流程演出"]:
            raise ValueError(f"{title}: unexpected header")
        for row in rows:
            if any(row[5:]):
                raise ValueError(f"{title}: unexpected data after column E")
            yield (row + [""] * 5)[:5]


# Insertions keep existing localization, music and staging keys intact.
INSERTIONS = {
    "lust_dream_2_negative": (3,),
    "power_reality_3_negative": (5,),
    "power_dream_3_positive": (9, 13, 28),
}
POWER_BLACK_KEYS = (
    "01 02 03 04 04b 04c 04d 04e 04f 04g 05 06 07 08 09 10 10b 10c 11 12 13 14 15"
).split()


def line_id(prefix, number):
    if prefix == "power_ending_negative":
        return f"{prefix}_{POWER_BLACK_KEYS[number - 1]}"
    position = number
    for insertion in INSERTIONS.get(prefix, ()):
        if position < insertion:
            break
        number -= 1
        if position == insertion:
            return f"{prefix}_{number:02}b"
    # The two closing thoughts traded places on both paths.
    if prefix in ("power_reality_3_positive", "power_reality_3_negative"):
        last = 22 if prefix.endswith("positive") else 25
        if number in (last - 1, last):
            number = 2 * last - 1 - number
    return f"{prefix}_{number:02}"


def dialogue(prefix, rows):
    lines = []
    for speaker, text, scene, cue, note in rows:
        key = line_id(prefix, len(lines) + 1)
        if not text.strip():
            raise ValueError(f"{key}: empty dialogue")
        line = dict(id=key, speaker="" if speaker == "旁白" else speaker,
                    text=text, scene=scene, cue=cue)
        if note:
            line["note"] = note
            if note in CONDITIONS:
                line["requires_reality_2"] = CONDITIONS[note]
            elif note.strip().startswith("if"):
                raise ValueError(f"{key}: unknown condition {note}")
        lines.append(line)
    return lines


def branch(prefix, rows, counts):
    parts = {"intro": []}
    current = "intro"
    for row in rows:
        if not any(row):
            continue
        # Some sheets mark the first spoken line in column D or E instead of a heading.
        heading = row[1] in ("白線", "黑線")
        marker = next((v for v in row[3:5] if v in ("【白線】", "【黑線】")), "")
        if heading or marker:
            marker = row[1] if heading else marker[1:-1]
            current = "positive" if marker == "白線" else "negative"
            if current in parts:
                raise ValueError(f"{prefix}: duplicate {current}")
            parts[current] = []
        if not heading:
            parts[current].append(row)
    if list(parts) != ["intro", "positive", "negative"] or tuple(map(len, parts.values())) != counts:
        raise ValueError(f"{prefix}: check branch markers and line counts, expected {counts}")
    return {key: dialogue(f"{prefix}_{key}", rows) for key, rows in parts.items()}


def common(rows):
    rows = list(rows)
    if len(rows) != 87 or rows[16][3] != "DAY2" or any(rows[38]):
        raise ValueError("Check common event boundaries")
    sections = {
        "2": {"intro": (19, 19), "good_before": (20, 20), "good_after": (21, 24),
              "bad_before": (25, 25), "bad_after": (26, 29), "bedtime": (30, 39)},
        "3": {"wake": (41, 46), "intro": (47, 49), "good_before": (50, 53),
              "good_after": (54, 62), "bad_before": (63, 67), "bad_after": (68, 76),
              "positive": (77, 82), "negative": (83, 88)},
    }
    for number, marker in [(19, "DAY2供品"), (20, "魯肉飯"), (25, "豬血湯"),
                           (41, "DAY3"), (47, "DAY3供品"), (50, "供品【白】"),
                           (53, "開始擲"), (63, "供品【黑】"), (67, "開始擲"),
                           (77, "白線"), (83, "黑線")]:
        if marker not in "".join(rows[number - 2][1:4]):
            raise ValueError(f"Check common event at row {number}")
    # Approved speaker correction for the soup exchange, without editing the sheet.
    if (rows[23][0], rows[24][0]) not in [("我", "筊杯"), ("筊杯", "我")]:
        raise ValueError("Check DAY2 soup speakers")
    rows[23][0], rows[24][0] = "筊杯", "我"
    events = {day: {key: dialogue(f"day_{day}_{key}", rows[start - 2:end - 1])
                  for key, (start, end) in ranges.items()} for day, ranges in sections.items()}
    # Keep the original final line's ID after splitting the prayer into two clicks.
    wake = events["3"]["wake"]
    wake[4]["id"], wake[5]["id"] = "day_3_wake_04b", "day_3_wake_05"
    apply_common_staging(events)
    return events


def apply_common_staging(events):
    # Move the reply after assigning IDs so localization keys remain stable.
    for offering in ("good", "bad"):
        day = events["2"]
        day[f"{offering}_before"].append(day[f"{offering}_after"].pop(0))
    for line in events["3"]["wake"][:3]:
        line["scene"] = "主角房間"


def import_story(directory, godot, text_only=False):
    story = {"common": common(read(directory, "每天的共同事件"))}
    routes = [("lust", "愛慾線_"), ("power", "權慾線_"), ("wealth", "財慾線_")]
    for index, (route, name) in enumerate(routes, 1):
        story[route] = {}
        for section, spec in SHEETS.items():
            if index >= len(spec):
                continue
            rows = read(directory, name + spec[0])
            if route == "wealth" and section == "ending":
                # Skip the standalone quotation mark note below the ending.
                rows = (row for row in rows if row != ["", "", "", "", "「」"])
            story[route][section] = branch(f"{route}_{section}", rows, spec[index])
    lines = [line for group in story.values() for event in group.values()
             for part in event.values() for line in part]
    strings = {line["id"]: line["text"] for line in lines}
    if len(strings) != len(lines):
        raise ValueError("Duplicate story IDs")
    catalog = sync_catalog(strings, godot, "later_days")
    for line in lines:
        line["text"] = catalog[line["id"]]
    output = ROOT / "data/later_days.json"
    if text_only:
        previous = json.loads(output.read_text(encoding="utf-8"))
        by_id = {line["id"]: line for group in previous.values() for event in group.values()
                 for part in event.values() for line in part}
        if by_id.keys() - strings.keys():
            raise ValueError("Text sync would remove existing story IDs")
        for line in lines:
            old = by_id.get(line["id"])
            if old is not None:
                merged = dict(old, speaker=line["speaker"], text=line["text"])
                line.clear()
                line.update(merged)
    temp = output.with_suffix(".tmp")
    temp.write_text(json.dumps(story, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(output)
    print(f"Synced {len(lines)} lines")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--text-only", action="store_true",
                        help="Keep existing staging and branch metadata by story ID")
    args = parser.parse_args()
    import_story(args.directory, args.godot, args.text_only)
