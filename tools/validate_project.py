#!/usr/bin/env python3
"""Static validator for Qhodam Legend (Godot 4.x project).

Validates:
1. project.godot main_scene, autoloads, and icon exist.
2. All .tscn files have valid format=3 header, matching load_steps, and valid ext_resource/sub_resource refs.
3. All res:// paths referenced across project.godot, .tscn, and .gd files exist.
4. Basic GDScript 2.0 checks (no Godot 3 legacy keywords, balanced delimiters, valid extends).
"""

from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ERRORS: list[str] = []
WARNINGS: list[str] = []


def resolve_res(res_path: str) -> pathlib.Path:
    rel = res_path.removeprefix("res://").lstrip("/")
    return ROOT / rel


def check_project_godot() -> None:
    proj = ROOT / "project.godot"
    if not proj.exists():
        ERRORS.append("Missing project.godot")
        return
    text = proj.read_text(encoding="utf-8")
    for m in re.finditer(r'res://[^"\'\s\)]+', text):
        p = resolve_res(m.group(0))
        if not p.exists():
            ERRORS.append(f"project.godot: missing resource {m.group(0)}")
    if 'run/main_scene="' not in text:
        ERRORS.append("project.godot: missing run/main_scene")
    if 'renderer/rendering_method="mobile"' not in text:
        WARNINGS.append("project.godot: renderer/rendering_method is not set to 'mobile'")


def check_scenes() -> None:
    tscn_files = sorted(ROOT.rglob("*.tscn"))
    if not tscn_files:
        ERRORS.append("No .tscn scene files found")
        return
    for scene in tscn_files:
        rel = scene.relative_to(ROOT)
        text = scene.read_text(encoding="utf-8")
        lines = text.splitlines()
        if not lines or not lines[0].startswith("[gd_scene "):
            ERRORS.append(f"{rel}: invalid or missing [gd_scene] header")
            continue
        m_steps = re.search(r"load_steps=(\d+)", lines[0])
        declared_steps = int(m_steps.group(1)) if m_steps else 1

        ext_ids: set[str] = set()
        sub_ids: set[str] = set()

        for m in re.finditer(r'\[ext_resource\s+[^\]]*path="(res://[^"]+)"[^\]]*id="([^"]+)"', text):
            res_path, res_id = m.group(1), m.group(2)
            ext_ids.add(res_id)
            if not resolve_res(res_path).exists():
                ERRORS.append(f"{rel}: missing ext_resource {res_path}")

        for m in re.finditer(r'\[sub_resource\s+[^\]]*id="([^"]+)"', text):
            sub_ids.add(m.group(1))

        expected_steps = len(ext_ids) + len(sub_ids) + 1
        if declared_steps != expected_steps:
            ERRORS.append(
                f"{rel}: load_steps={declared_steps}, expected {expected_steps} "
                f"({len(ext_ids)} ext + {len(sub_ids)} sub + 1)"
            )

        for m in re.finditer(r'ExtResource\("([^"]+)"\)', text):
            if m.group(1) not in ext_ids:
                ERRORS.append(f"{rel}: undefined ExtResource(\"{m.group(1)}\")")

        for m in re.finditer(r'SubResource\("([^"]+)"\)', text):
            if m.group(1) not in sub_ids:
                ERRORS.append(f"{rel}: undefined SubResource(\"{m.group(1)}\")")

        # Verify node parent paths exist
        node_paths: set[str] = set()
        root_name = None
        for m in re.finditer(r'^\[node\s+([^\]]+)\]', text, re.MULTILINE):
            attrs = m.group(1)
            nm = re.search(r'name="([^"]+)"', attrs)
            pm = re.search(r'parent="([^"]+)"', attrs)
            if not nm:
                continue
            name = nm.group(1)
            if pm is None:
                root_name = name
                node_paths.add(".")
            else:
                parent = pm.group(1)
                if parent not in node_paths:
                    ERRORS.append(f"{rel}: node '{name}' references missing parent '{parent}'")
                full = name if parent == "." else f"{parent}/{name}"
                node_paths.add(full)
        if root_name is None:
            ERRORS.append(f"{rel}: missing root node")


def check_gdscripts() -> None:
    gd_files = sorted(ROOT.rglob("*.gd"))
    if not gd_files:
        ERRORS.append("No .gd script files found")
        return

    legacy_patterns = [
        (r"^\s*export\s+var\b", "Godot 3 'export var' (use @export var)"),
        (r"^\s*onready\s+var\b", "Godot 3 'onready var' (use @onready var)"),
        (r"\bKinematicBody\b", "Godot 3 'KinematicBody' (use CharacterBody3D)"),
        (r"\bSpatial\b", "Godot 3 'Spatial' (use Node3D)"),
        (r"\byield\s*\(", "Godot 3 'yield(' (use await)"),
        (r"\bmove_and_slide\s*\([^)]+", "Godot 3 'move_and_slide(vel)' (no args in Godot 4)"),
    ]

    class_names: dict[str, pathlib.Path] = {}

    for gd in gd_files:
        rel = gd.relative_to(ROOT)
        text = gd.read_text(encoding="utf-8")

        if not re.search(r"^extends\s+\w+", text, re.MULTILINE):
            ERRORS.append(f"{rel}: missing 'extends' declaration")

        cm = re.search(r"^class_name\s+(\w+)", text, re.MULTILINE)
        if cm:
            cname = cm.group(1)
            if cname in class_names:
                ERRORS.append(f"{rel}: duplicate class_name '{cname}' (already in {class_names[cname]})")
            else:
                class_names[cname] = rel

        # Check referenced res:// paths
        for m in re.finditer(r'res://[^"\'\s\)]+', text):
            if not resolve_res(m.group(0)).exists():
                ERRORS.append(f"{rel}: missing resource {m.group(0)}")

        # Legacy Godot 3 keyword check
        for lineno, line in enumerate(text.splitlines(), start=1):
            stripped = line.strip()
            if stripped.startswith("#"):
                continue
            for pat, msg in legacy_patterns:
                if re.search(pat, line):
                    ERRORS.append(f"{rel}:{lineno}: {msg}")

        # Balanced delimiter check (ignoring strings & comments)
        stack: list[tuple[str, int]] = []
        pairs = {"(": ")", "[": "]", "{": "}"}
        closers = {v: k for k, v in pairs.items()}
        in_str: str | None = None
        for lineno, line in enumerate(text.splitlines(), start=1):
            i = 0
            while i < len(line):
                ch = line[i]
                if in_str:
                    if ch == "\\":
                        i += 2
                        continue
                    if ch == in_str:
                        in_str = None
                else:
                    if ch == "#":
                        break
                    if ch in ('"', "'"):
                        in_str = ch
                    elif ch in pairs:
                        stack.append((ch, lineno))
                    elif ch in closers:
                        if not stack or stack[-1][0] != closers[ch]:
                            ERRORS.append(f"{rel}:{lineno}: unmatched closing '{ch}'")
                        else:
                            stack.pop()
                i += 1
        for opener, lineno in stack:
            ERRORS.append(f"{rel}:{lineno}: unclosed '{opener}'")


def main() -> int:
    check_project_godot()
    check_scenes()
    check_gdscripts()

    gd_count = len(list(ROOT.rglob("*.gd")))
    tscn_count = len(list(ROOT.rglob("*.tscn")))
    print(f"Scanned {tscn_count} scenes and {gd_count} GDScript files.")

    for w in WARNINGS:
        print(f"[WARN] {w}")
    for e in ERRORS:
        print(f"[ERROR] {e}")

    if ERRORS:
        print(f"\nFAILED with {len(ERRORS)} error(s).")
        return 1
    print("\nPASSED static validation with 0 errors.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
