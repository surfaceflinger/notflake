#!/usr/bin/env python3
"""Render the Catppuccin Mocha Telegram theme with base16 colors."""

import json
import re
import struct
import sys
import zipfile
import zlib

# catppuccin mocha color -> base16 slot
MAP = {
    "11111b": "base00",  # crust
    "1e1e2e": "base00",  # base
    "181825": "base01",  # mantle
    "313244": "base02",  # surface0
    "45475a": "base02",  # surface1
    "585b70": "base03",  # surface2
    "6c7086": "base03",  # overlay0
    "7f849c": "base04",  # overlay1
    "9399b2": "base04",  # overlay2
    "a6adc8": "base04",  # subtext0
    "bac2de": "base05",  # subtext1
    "cdd6f4": "base05",  # text
    "f5e0dc": "base06",  # rosewater
    "f2cdcd": "base0D",  # flamingo
    "f5c2e7": "base0D",  # pink
    "cba6f7": "base0E",  # mauve
    "b4befe": "base0E",  # lavender
    "f38ba8": "base08",  # red
    "eba0ac": "base08",  # maroon
    "fab387": "base09",  # peach
    "f9e2af": "base0A",  # yellow
    "a6e3a1": "base0B",  # green
    "94e2d5": "base0C",  # teal
    "89dceb": "base0C",  # sky
    "74c7ec": "base0D",  # sapphire
    "89b4fa": "base0D",  # blue
}

COLOR = re.compile(r"#([0-9a-fA-F]{6})([0-9a-fA-F]{2})?")

# tdesktop reads a palette as `key: value;` only, so the catppuccin header
# (name, shortname, dark, wallpaper) has to go
HEADER = ("name:", "shortname:", "dark:", "wallpaper:")


def normalize(line):
    body, sep, comment = line.partition("//")
    body = body.strip()
    if not body:
        return ""
    if not body.endswith(";"):
        body += ";"
    return body + (" " + sep + comment.strip() if sep else "") + "\n"


# tdesktop reads a palette as `key: value;` only, so the catppuccin header
# (name, shortname, dark, wallpaper) has to go
HEADER = ("name:", "shortname:", "dark:", "wallpaper:")


def solid_png(rgb, size=256):
    row = b"\x00" + bytes(rgb) * size
    raw = row * size

    def chunk(kind, data):
        return (
            struct.pack(">I", len(data))
            + kind
            + data
            + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)
        )

    header = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", header)
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )


def hexify(rgb):
    return "".join(f"{channel:02X}" for channel in rgb)


def main():
    source, output, palette_path = sys.argv[1:4]
    palette = {
        key: tuple(int(value[i : i + 2], 16) for i in (0, 2, 4))
        for key, value in json.loads(open(palette_path).read()).items()
    }
    accent = hexify(palette["base0D"])

    def replace(match):
        slot = MAP.get(match.group(1).lower())
        if slot is None:
            return match.group(0)
        return "#" + hexify(palette[slot]) + (match.group(2) or "")

    lines = []
    for line in open(source, encoding="utf-8"):
        if line.startswith(HEADER):
            continue
        if line.startswith("ctpAccent:"):
            line = f"ctpAccent: #{accent};\n"
        lines.append(normalize(COLOR.sub(replace, line)))

    with zipfile.ZipFile(output, "w", zipfile.ZIP_DEFLATED) as theme:
        theme.writestr("colors.tdesktop-theme", "".join(lines))
        # a theme without a background makes telegram ask for a wallpaper
        theme.writestr("background.png", solid_png(palette["base00"]))


if __name__ == "__main__":
    main()
