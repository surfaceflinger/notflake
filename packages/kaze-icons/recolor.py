"""Apply a base16 palette to Kaze and its Breeze fallback icons."""

import colorsys
import json
import os
import re
import sys
from pathlib import Path

# blue shades used by Kaze's 64x64 folder/place icons
BLUES = {
    "2088ee",
    "54b2f7",
    "38a4f2",
    "1c77e1",
    "1b71d7",
    "2179cb",
    "b4d8f1",
    "b5d8f1",
    "afd0e7",
    "2381e5",
    "2484e6",
    "2d91eb",
    "217ee4",
    "359ef0",
    "2c90eb",
    "349cef",
    "3096ed",
    "2a8dea",
}

COLOR = re.compile(r"#[0-9a-fA-F]{6}")


def rgb(value):
    return tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))


def hx(value):
    return "#" + "".join(f"{round(channel):02X}" for channel in value)


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def lightness(value):
    return colorsys.rgb_to_hls(*(channel / 255 for channel in value))[1]


def replace(path, mapping):
    text = path.read_text()
    replaced = COLOR.sub(
        lambda match: mapping.get(match.group(0)[1:].lower(), match.group(0)),
        text,
    )
    if replaced != text:
        path.write_text(replaced)
    return replaced


def folder_colors(palette):
    dark = rgb(palette["base0F"])
    accent = rgb(palette["base0E"])
    light = mix(accent, rgb(palette["base05"]), 0.55)
    mapping = {}
    for blue in BLUES:
        level = lightness(rgb(blue))
        if level <= 0.46:
            target = dark
        elif level <= 0.58:
            target = mix(dark, accent, (level - 0.46) / (0.58 - 0.46))
        elif level >= 0.85:
            target = light
        else:
            target = mix(accent, light, (level - 0.58) / (0.85 - 0.58))
        mapping[blue] = hx(target)
    return mapping


def breeze_colors(palette):
    roles = {
        "fcfcfc": "base0E",
        "232629": "base0F",
        "3daee9": "base0D",
        "3498db": "base0D",
        "3daee6": "base0D",
        "3593e6": "base0D",
        "1a73e8": "base0D",
        "197cf1": "base0D",
        "22a7f0": "base0D",
        "da4453": "base08",
        "e74c3c": "base08",
        "ff4747": "base08",
        "f67400": "base09",
        "fdbc4b": "base0A",
        "27ae60": "base0B",
        "2ecc71": "base0B",
        "2a2e32": "base00",
    }
    return {source: "#" + palette[slot] for source, slot in roles.items()}


def kaze_colors(theme, palette):
    foreground = "base0E" if theme == "Kaze-dark" else "base0F"
    mapping = {
        ("dddddd" if theme == "Kaze-dark" else "111111"): "#" + palette[foreground]
    }
    mapping["f95d5d"] = "#" + palette["base08"]
    return mapping


def main():
    icons, palette_path = sys.argv[1:3]
    palette = {
        key: value.lstrip("#").lower()
        for key, value in json.loads(Path(palette_path).read_text()).items()
    }

    folders = folder_colors(palette)
    for path in Path(icons).glob("Kaze-*/64x64/places/*.svg"):
        replaced = replace(path, folders)
        for match in COLOR.finditer(replaced):
            if match.group(0)[1:].lower() in BLUES:
                raise SystemExit(f"{path}: leftover directory blue {match.group(0)}")

    for theme in ("Kaze-dark", "Kaze-light", "Kaze-twilight"):
        mapping = kaze_colors(theme, palette)
        for path in (Path(icons) / theme / "24x24").rglob("*.svg"):
            replace(path, mapping)

    breeze = breeze_colors(palette)
    for theme in ("breeze", "breeze-dark"):
        root = Path(icons) / theme
        for dirpath, _, filenames in os.walk(root):
            for filename in filenames:
                if not filename.endswith(".svg"):
                    continue
                path = Path(dirpath) / filename
                if path.is_symlink():
                    continue
                text = path.read_text(errors="ignore")
                if "ColorScheme-" in text or "currentColor" in text:
                    replace(path, breeze)


if __name__ == "__main__":
    main()
