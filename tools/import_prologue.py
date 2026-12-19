"""Convert a 序章 CSV export via the installed LocalizationSync 1.0.0 plugin."""
import argparse
import csv
import io
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = Path("addons/localization_sync/scripts/localization_sync_download.gd")
# The source has no ID column. Keep names stable when editing a section.
KEYS = {
    "intro": """dawn hope savings ration hunger fate cult followers offerings stomach
        noise neighbor police pause chance religion ritual devotion dizzy wings
        gift voice shock hallucination command protest""",
    "cast": "throw desire",
    "burn": "fear lighter silence refusal death odor police loss property neighbors end",
    "eat": """hunger prayer chicken feast feathers cook aroma crispy delicious strange
        thanks satisfied stomach wail meal end""",
}
ACTIONS = {"擲筊": "cast", "燒掉它": "burn", "吃掉它": "eat"}
ROUTES = {"色慾": "lust", "財慾": "wealth", "權慾": "power"}


def parse(rows):
    if next(rows)[:5] != ["角色", "對話", "場景", "流程演出", ""]:
        raise ValueError("Expected 序章 columns A:E")
    sections = {key: [] for key in KEYS}
    section = "intro"
    choices = {}
    for number, row in enumerate(rows, 2):
        if not any(row):
            continue
        speaker, text, scene, cue, options = (row + [""] * 5)[:5]
        if not speaker.strip() or not text.strip() or any(row[5:]):
            raise ValueError(f"Invalid 序章 row {number}")
        if cue in ACTIONS:
            section = ACTIONS[cue]
        lines = sections[section]
        names = KEYS[section].split()
        if len(lines) >= len(names):
            raise ValueError(f"Unexpected line in {section} at {number}, check IDs")
        if speaker.strip() == "旁白":
            speaker = ""
        line = dict(id=f"prologue_{section}_{names[len(lines)]}", speaker=speaker,
                    text=text, scene=scene, cue=cue)
        lines.append(line)
        if options:
            line["options"] = options
            header, *items = options.splitlines()
            if header != "選項：" or len(items) != 3 or any(not x.startswith("→") for x in items):
                raise ValueError(f"Invalid choices at {number}")
            if section in choices or len(lines) != len(names):
                raise ValueError(f"Unexpected choice at {number}")
            if section == "intro":
                if {x[1:] for x in items} != set(ACTIONS):
                    raise ValueError(f"Unknown actions at {number}")
                labels = cue.removeprefix("出現按鍵：").split(",")
                choices[section] = {}
                for label in labels:
                    matches = [key for token, key in (("擲筊", "cast"), ("晚餐", "eat"), ("燒", "burn"))
                               if token in label]
                    if len(matches) != 1 or matches[0] in choices[section]:
                        raise ValueError(f"Ambiguous action at {number}: {label}")
                    choices[section][matches[0]] = label.strip()
                section = "cast"
            elif section == "cast":
                choices[section] = {}
                for item in items:
                    label, target = item[1:].split("（決定")
                    if not target.endswith("路線）"):
                        raise ValueError(f"Invalid route at {number}: {target}")
                    choices[section][ROUTES[target.removesuffix("路線）")]] = label
            else:
                raise ValueError(f"Unexpected choice at {number}")
    for key, lines in sections.items():
        if len(lines) != len(KEYS[key].split()):
            raise ValueError(f"Incomplete {key}, check branch annotations and IDs")
        if key in ("burn", "eat") and "BAD END" not in lines[-1]["text"]:
            raise ValueError(f"Missing {key} ending")
    for key, targets in (("intro", ACTIONS), ("cast", ROUTES)):
        if set(choices.get(key, {})) != set(targets.values()):
            raise ValueError(f"Missing {key} choices")
    return dict(dialogue=sections.pop("intro"), branches=sections,
                choices=choices["intro"], routes=choices["cast"])


# Isolate the plugin's destructive CSV cleanup and replace editor polling with
# a synchronous headless import. No Apps Script deployment or credentials needed.
BRIDGE = """extends SceneTree
class Download extends "res://addons/localization_sync/scripts/localization_sync_download.gd":
    func _poll_translations(_dirs):
        pass

func _initialize():
    var button = Download.new()
    button._on_request_completed(0, 200, [], FileAccess.get_file_as_bytes("res://response.json"))
    button.free()
    quit()
"""
READ = """extends SceneTree
func _initialize():
    var catalog = load("res://addons/localization_sync/csv/{name}/{name}.zh_TW.translation")
    var texts = {}
    for key in JSON.parse_string(FileAccess.get_file_as_string("res://keys.json")):
        texts[key] = catalog.get_message(key)
    var output = FileAccess.open("res://texts.json", FileAccess.WRITE)
    output.store_string(JSON.stringify(texts))
    output.close()
    quit()
"""


def sync(story, godot):
    lines = story["dialogue"] + sum(story["branches"].values(), [])
    strings = {line["id"]: line["text"] for line in lines}
    if len(strings) != len(lines):
        raise ValueError("Duplicate dialogue ID")
    for group in ("choices", "routes"):
        strings.update({f"prologue_{key}": value for key, value in story[group].items()})
    catalog = sync_catalog(strings, godot, "prologue")
    for line in lines:
        line["text"] = catalog[line["id"]]
    for group in ("choices", "routes"):
        for key in story[group]:
            story[group][key] = catalog[f"prologue_{key}"]


def sync_catalog(strings, godot, name):
    buf = io.StringIO()
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(["keys", "zh_TW"])
    writer.writerows(strings.items())
    with tempfile.TemporaryDirectory() as directory:
        path = Path(directory)
        (path / PLUGIN).parent.mkdir(parents=True)
        shutil.copy(ROOT / PLUGIN, path / PLUGIN)
        (path / "project.godot").write_text("config_version=5\n")
        (path / "response.json").write_text(json.dumps([dict(Name=name, Data=buf.getvalue())]))
        (path / "keys.json").write_text(json.dumps(list(strings)))
        (path / "sync.gd").write_text(BRIDGE)
        (path / "read.gd").write_text(READ.replace("{name}", name))
        for args in (["-s", "sync.gd"], ["--import"], ["-s", "read.gd"]):
            subprocess.run([godot, "--headless", *args], cwd=path, check=True, timeout=60)
        catalog = json.loads((path / "texts.json").read_text(encoding="utf-8"))
    for key, value in strings.items():
        if not value.strip() or catalog.get(key) != value:
            raise ValueError(f"Missing or changed zh_TW translation for {key}")
    return catalog


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", type=Path)
    parser.add_argument("--godot", default="godot")
    args = parser.parse_args()
    with args.csv.open(encoding="utf-8-sig", newline="") as source:
        story = parse(csv.reader(source))
    sync(story, args.godot)
    output = ROOT / "data/prologue.json"
    temp = output.with_suffix(".tmp")
    temp.write_text(json.dumps(story, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    temp.replace(output)
