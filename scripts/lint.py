#!/usr/bin/env python3
"""Static checks for infra-lab content. Parses files only; never executes content scripts.

    python3 scripts/lint.py
"""
import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
LEVELS = {"l1", "l2", "l3", "l4"}
errors: list[str] = []


def err(path: Path, msg: str) -> None:
    errors.append(f"{path.relative_to(ROOT)}: {msg}")


def front_matter(path: Path):
    text = path.read_text()
    m = re.match(r"^---\n(.*?)\n---\n(.*)$", text, re.S)
    if not m:
        err(path, "missing YAML front matter (--- ... ---)")
        return None, ""
    try:
        return yaml.safe_load(m.group(1)) or {}, m.group(2)
    except yaml.YAMLError as e:
        err(path, f"front matter is not valid YAML: {e}")
        return None, ""


def check_challenge(index: Path, is_template: bool) -> None:
    fm, body = front_matter(index)
    if fm is None:
        return
    folder = index.parent

    if fm.get("kind") != "challenge":
        err(index, "kind must be 'challenge'")
    for key in ("title", "description", "difficulty", "createdAt"):
        if not fm.get(key):
            err(index, f"missing '{key}'")
    if not (fm.get("playground") or {}).get("name"):
        err(index, "missing playground.name")

    tags = set(fm.get("tagz") or [])
    if not tags & LEVELS:
        err(index, "tagz must include a level: l1, l2, l3 or l4")

    tasks = fm.get("tasks") or {}
    regular = {n for n, t in tasks.items() if not (t or {}).get("init")}
    if not regular:
        err(index, "no verification tasks (every challenge needs at least one)")
    for n, t in tasks.items():
        if not (t or {}).get("run"):
            err(index, f"task '{n}' has no 'run' script")
        for dep in (t or {}).get("needs") or []:
            if dep not in tasks:
                err(index, f"task '{n}' needs unknown task '{dep}'")

    shown = set(re.findall(r":name:\s*([A-Za-z0-9_]+)", body))
    for n in shown - set(tasks):
        err(index, f"markdown references unknown task '{n}'")
    for n in regular - shown:
        err(index, f"verification task '{n}' is not shown in the markdown (simple-task / user-input-task)")

    if "::hint-box" not in body and not is_template:
        err(index, "no hint-box hints")
    for f in ("solution.md", ".solution-01.sh"):
        if not (folder / f).exists():
            err(folder, f"missing {f}")

    for sf in (fm.get("playground") or {}).get("startupFiles") or []:
        src = sf.get("source", "")
        if src.startswith("__static__/"):
            p = folder / src
            built_from = folder / re.sub(r"\.(tar\.gz|tgz|tar)$", "", Path(src).name)
            if not p.exists() and not built_from.is_dir():
                err(index, f"startup file source '{src}' not found (and no '{built_from.name}/' folder to build it from)")

    if not is_template:
        if not re.match(r"^[a-z0-9]+(-[a-z0-9]+)+$", folder.name):
            err(folder, "folder name must be lowercase-with-dashes")
        if re.search(r"__(NAME|TITLE|TOPIC|DATE)__", index.read_text()):
            err(index, "template placeholders left unreplaced")


def check_playground(path: Path) -> None:
    try:
        m = yaml.safe_load(path.read_text()) or {}
    except yaml.YAMLError as e:
        err(path, f"invalid YAML: {e}")
        return
    if m.get("kind") != "playground":
        err(path, "kind must be 'playground'")
    if m.get("name") != path.stem:
        err(path, f"name '{m.get('name')}' must match file name '{path.stem}'")
    if not m.get("base"):
        err(path, "missing 'base'")
    for n, t in ((m.get("playground") or {}).get("initTasks") or {}).items():
        if not (t or {}).get("run"):
            err(path, f"init task '{n}' has no 'run' script")


def check_syllabus(path: Path) -> None:
    try:
        s = yaml.safe_load(path.read_text()) or {}
    except yaml.YAMLError as e:
        err(path, f"invalid YAML: {e}")
        return
    existing = {p.name for p in (ROOT / "challenges").iterdir() if p.is_dir()}
    playgrounds = {p.stem for p in (ROOT / "playgrounds").glob("*.yaml")}
    for tool, t in (s.get("tools") or {}).items():
        if t.get("template") and t["template"] not in playgrounds:
            err(path, f"{tool}: template '{t['template']}' not found in playgrounds/")
        domains = t.get("domains") or {}
        keys = {f"{d}/{k}" for d, dd in domains.items() for k in (dd.get("topics") or {})}
        for d, dd in domains.items():
            for k, topic in (dd.get("topics") or {}).items():
                for r in topic.get("requires") or []:
                    if r not in keys:
                        err(path, f"{tool}/{d}/{k}: requires unknown topic '{r}'")
                if topic.get("status") not in {"todo", "learning", "done", "review"}:
                    err(path, f"{tool}/{d}/{k}: status must be todo|learning|done|review")
                for c in topic.get("challenges") or []:
                    if c not in existing:
                        err(path, f"{tool}/{d}/{k}: challenge '{c}' not found in challenges/")


for idx in sorted((ROOT / "challenges").glob("*/index.md")):
    check_challenge(idx, is_template=False)
for idx in sorted((ROOT / "templates").glob("*/index.md")):
    check_challenge(idx, is_template=True)
for pg in sorted((ROOT / "playgrounds").glob("*.yaml")):
    check_playground(pg)
check_syllabus(ROOT / "SYLLABUS.yaml")

if errors:
    print("\n".join(errors))
    print(f"\n{len(errors)} problem(s) found")
    sys.exit(1)
print("lint ok")
