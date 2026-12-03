#!/usr/bin/env python3
"""Rewrite the light NotepadNext lexer styles with a base16 dark palette."""

import colorsys
import json
import re
import sys
from pathlib import Path


def parse_palette(raw):
    return {
        name: tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))
        for name, value in raw.items()
    }


def to_hsv(rgb):
    return colorsys.rgb_to_hsv(*(channel / 255 for channel in rgb))


def hue_slot(hue):
    degrees = hue * 360
    if degrees < 20 or degrees >= 340:
        return "base08"
    if degrees < 45:
        return "base09"
    if degrees < 70:
        return "base0A"
    if degrees < 165:
        return "base0B"
    if degrees < 200:
        return "base0C"
    if degrees < 265:
        return "base0D"
    return "base0E"


def foreground(palette, rgb):
    hue, saturation, value = to_hsv(rgb)
    if saturation < 0.15:
        if value < 0.3:
            return palette["base05"]
        if value < 0.7:
            return palette["base04"]
        return palette["base03"]
    return palette[hue_slot(hue)]


def background(palette, rgb):
    hue, saturation, value = to_hsv(rgb)
    if saturation < 0.12:
        return palette["base00"] if value > 0.85 else palette["base01"]
    tint = palette[hue_slot(hue)]
    return tuple(
        round(0.75 * dark + 0.25 * light)
        for dark, light in zip(palette["base00"], tint)
    )


def rewrite(text, attribute, convert, palette):
    pattern = re.compile("(" + attribute + r"\s*=\s*rgb\(0x)([0-9A-Fa-f]{6})(\))")

    def replace(match):
        rgb = tuple(int(match.group(2)[i : i + 2], 16) for i in (0, 2, 4))
        hex_value = "".join(f"{channel:02X}" for channel in convert(palette, rgb))
        return match.group(1) + hex_value + match.group(3)

    return pattern.sub(replace, text)


def main():
    palette = parse_palette(json.loads(Path(sys.argv[1]).read_text()))
    for directory in sys.argv[2:]:
        for path in Path(directory).glob("*.lua"):
            text = path.read_text()
            patched = rewrite(text, "fgColor", foreground, palette)
            patched = rewrite(patched, "bgColor", background, palette)
            path.write_text(patched)


if __name__ == "__main__":
    main()
