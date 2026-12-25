"""Rewrite NotepadNext lexer styles, editor defaults, and tab CSS with a base16 palette."""

import colorsys
import json
import re
import sys
from pathlib import Path


def bgr(rgb):
    return f"0x{rgb[::-1].hex().upper()}"


def abgr(rgb, alpha=0xFF):
    return f"0x{alpha:02X}{rgb[::-1].hex().upper()}"


def css(rgb):
    return f"#{rgb.hex().upper()}"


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
    return bytes(
        round(0.75 * dark + 0.25 * light)
        for dark, light in zip(palette["base00"], tint)
    )


def rewrite_lua(text, attribute, convert, palette):
    pattern = re.compile("(" + attribute + r"\s*=\s*rgb\(0x)([0-9A-Fa-f]{6})(\))")

    def replace(match):
        color = convert(palette, bytes.fromhex(match.group(2)))
        return match.group(1) + color.hex().upper() + match.group(3)

    return pattern.sub(replace, text)


def replace_exact(path, replacements):
    text = path.read_text()
    for old, new in replacements:
        assert old in text, f"{path}: expected snippet not found: {old!r}"
        text = text.replace(old, new, 1)
    path.write_text(text)


def patch_editors(src, p):
    def color(method, target, old, new):
        return (
            f"editor->{method}({target}, {old});",
            f"editor->{method}({target}, {new});",
        )

    def element(name, old, rgb):
        return color("setElementColour", f"SC_ELEMENT_{name}", old, abgr(rgb))

    def style(name, old_fg, old_bg, fg, bg):
        return [
            color("styleSetFore", f"STYLE_{name}", old_fg, bgr(fg)),
            color("styleSetBack", f"STYLE_{name}", old_bg, bgr(bg)),
        ]

    default = style("DEFAULT", "0x000000", "0xFFFFFF", p["base05"], p["base00"])
    replace_exact(
        src / "EditorManager.cpp",
        [
            color("markerSetFore", "i", "0xF3F3F3", bgr(p["base00"])),
            color("markerSetBack", "i", "0x808080", bgr(p["base03"])),
            color("markerSetBackSelected", "i", "0x0000FF", bgr(p["base0D"])),
            color(
                "markerSetBack", "MARK_HIDELINESUNDERLINE", "0x77CC77", bgr(p["base0B"])
            ),
            (
                "editor->setEdgeColour(0x80FFFF);",
                f"editor->setEdgeColour({bgr(p['base02'])});",
            ),
            (
                "editor->setElementColour(SC_ELEMENT_SELECTION_INACTIVE_BACK, 0xFFE0E0E0);",
                "\n    ".join(
                    [
                        f"editor->setElementColour(SC_ELEMENT_SELECTION_BACK, {abgr(p['base02'])});",
                        f"editor->setElementColour(SC_ELEMENT_SELECTION_ADDITIONAL_BACK, {abgr(p['base02'])});",
                        f"editor->setElementColour(SC_ELEMENT_SELECTION_INACTIVE_BACK, {abgr(p['base02'], 0xAA)});",
                        f"editor->setElementColour(SC_ELEMENT_CARET, {abgr(p['base05'])});",
                        f"editor->setElementColour(SC_ELEMENT_CARET_ADDITIONAL, {abgr(p['base04'])});",
                    ]
                ),
            ),
            element("CARET_LINE_BACK", "0xFFFFE8E8", p["base01"]),
            element("WHITE_SPACE", "0xFFD0D0D0", p["base03"]),
            element("FOLD_LINE", "0xFFA0A0A0", p["base02"]),
            color("setFoldMarginColour", "true", "0xFFFFFF", bgr(p["base01"])),
            color("setFoldMarginHiColour", "true", "0xE9E9E9", bgr(p["base01"])),
            *default,
            *style("LINENUMBER", "0x808080", "0xE4E4E4", p["base03"], p["base01"]),
            *style("BRACELIGHT", "0x0000FF", "0xFFFFFF", p["base0D"], p["base02"]),
            *style("BRACEBAD", "0x000080", "0xFFFFFF", p["base08"], p["base02"]),
            *style("INDENTGUIDE", "0xC0C0C0", "0xFFFFFF", p["base02"], p["base00"]),
        ],
    )
    replace_exact(src / "docks" / "LuaConsoleDock.cpp", default)


def patch_stylesheet(path, p):
    path.write_text(
        f"""QStatusBar {{
    border-top: 1px solid {css(p["base02"])};
}}

ads--CDockWidgetTab ads--CElidingLabel {{
    color: {css(p["base05"])};
}}

ads--CDockWidgetTab {{
    background: {css(p["base01"])};
    margin-top: 2px;
    border-left: 1px solid {css(p["base02"])};
    border-top: 2px solid {css(p["base02"])};
    border-right: 1px solid {css(p["base02"])};
    padding: 2px 2px 0px 2px;
    border-top-left-radius: 2px;
    border-top-right-radius: 2px;
}}

ads--CDockWidgetTab[activeTab="true"] {{
    background: {css(p["base00"])};
    border-top: 4px solid {css(p["base0E"])};
    padding-bottom: 2px;
    margin-top: 1px;
}}

ads--CDockWidgetTab[focused="true"] {{
    background: {css(p["base00"])};
    border-top: 4px solid {css(p["base0D"])};
    padding-bottom: 2px;
    margin-top: 1px;
}}

ads--CDockWidgetTab:hover[activeTab="false"] {{
    background: {css(p["base02"])};
}}

ads--CDockAreaTitleBar {{
    background: transparent;
    border-bottom: 1px solid {css(p["base02"])};
    padding-bottom: 0px;
}}

ads--CDockWidgetTab[activeTab="false"] QLabel {{
    color: {css(p["base04"])};
}}

#tabCloseButton {{
    background: transparent;
    margin-bottom: 1px;
    margin-left: 4px;
    border: none;
    padding: 0px -2px;
}}

#tabCloseButton:hover {{
    border: 1px solid {css(p["base08"])};
    background-color: {css(p["base08"])};
    color: {css(p["base00"])};
}}

#tabCloseButton:pressed {{
    background: {css(p["base08"])};
}}

#QuickFindWidget {{
    border-left: 1px solid {css(p["base02"])};
    border-right: 1px solid {css(p["base02"])};
    border-bottom: 3px solid {css(p["base0D"])};
    background: palette(window);
}}
"""
    )


def main():
    colors = json.loads(Path(sys.argv[1]).read_text())
    palette = {k: bytes.fromhex(v.removeprefix("#")) for k, v in colors.items()}
    src = Path(sys.argv[2])

    for path in (src / "languages").glob("*.lua"):
        text = path.read_text()
        patched = rewrite_lua(text, "fgColor", foreground, palette)
        patched = rewrite_lua(patched, "bgColor", background, palette)
        path.write_text(patched)

    patch_editors(src, palette)
    patch_stylesheet(src / "stylesheets" / "npp.css", palette)


if __name__ == "__main__":
    main()
