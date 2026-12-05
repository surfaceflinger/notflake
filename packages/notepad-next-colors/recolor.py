#!/usr/bin/env python3
"""Rewrite NotepadNext lexer styles, editor defaults, and tab CSS with a base16 palette."""

import colorsys
import json
import re
import sys
from pathlib import Path


def parse_palette(raw):
    return {
        name: tuple(int(value.lstrip("#")[i : i + 2], 16) for i in (0, 2, 4))
        for name, value in raw.items()
    }


def bgr(rgb):
    r, g, b = rgb
    return f"0x{b:02X}{g:02X}{r:02X}"


def abgr(rgb, alpha=0xFF):
    r, g, b = rgb
    return f"0x{alpha:02X}{b:02X}{g:02X}{r:02X}"


def css(rgb):
    r, g, b = rgb
    return f"#{r:02X}{g:02X}{b:02X}"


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


def rewrite_lua(text, attribute, convert, palette):
    pattern = re.compile("(" + attribute + r"\s*=\s*rgb\(0x)([0-9A-Fa-f]{6})(\))")

    def replace(match):
        rgb = tuple(int(match.group(2)[i : i + 2], 16) for i in (0, 2, 4))
        hex_value = "".join(f"{channel:02X}" for channel in convert(palette, rgb))
        return match.group(1) + hex_value + match.group(3)

    return pattern.sub(replace, text)


def replace_exact(path, replacements):
    text = path.read_text()
    for old, new in replacements:
        assert old in text, f"{path}: expected snippet not found: {old!r}"
        text = text.replace(old, new, 1)
    path.write_text(text)


def patch_editor_manager(path, p):
    replace_exact(
        path,
        [
            (
                "editor->markerSetFore(i, 0xF3F3F3);",
                f"editor->markerSetFore(i, {bgr(p['base00'])});",
            ),
            (
                "editor->markerSetBack(i, 0x808080);",
                f"editor->markerSetBack(i, {bgr(p['base03'])});",
            ),
            (
                "editor->markerSetBackSelected(i, 0x0000FF);",
                f"editor->markerSetBackSelected(i, {bgr(p['base0D'])});",
            ),
            (
                "editor->markerSetBack(MARK_HIDELINESUNDERLINE, 0x77CC77);",
                f"editor->markerSetBack(MARK_HIDELINESUNDERLINE, {bgr(p['base0B'])});",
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
            (
                "editor->setElementColour(SC_ELEMENT_CARET_LINE_BACK, 0xFFFFE8E8);",
                f"editor->setElementColour(SC_ELEMENT_CARET_LINE_BACK, {abgr(p['base01'])});",
            ),
            (
                "editor->setElementColour(SC_ELEMENT_WHITE_SPACE, 0xFFD0D0D0);",
                f"editor->setElementColour(SC_ELEMENT_WHITE_SPACE, {abgr(p['base03'])});",
            ),
            (
                "editor->setElementColour(SC_ELEMENT_FOLD_LINE, 0xFFA0A0A0);",
                f"editor->setElementColour(SC_ELEMENT_FOLD_LINE, {abgr(p['base02'])});",
            ),
            (
                "editor->setFoldMarginColour(true, 0xFFFFFF);",
                f"editor->setFoldMarginColour(true, {bgr(p['base01'])});",
            ),
            (
                "editor->setFoldMarginHiColour(true, 0xE9E9E9);",
                f"editor->setFoldMarginHiColour(true, {bgr(p['base01'])});",
            ),
            (
                "editor->styleSetFore(STYLE_DEFAULT, 0x000000);",
                f"editor->styleSetFore(STYLE_DEFAULT, {bgr(p['base05'])});",
            ),
            (
                "editor->styleSetBack(STYLE_DEFAULT, 0xFFFFFF);",
                f"editor->styleSetBack(STYLE_DEFAULT, {bgr(p['base00'])});",
            ),
            (
                "editor->styleSetFore(STYLE_LINENUMBER, 0x808080);",
                f"editor->styleSetFore(STYLE_LINENUMBER, {bgr(p['base03'])});",
            ),
            (
                "editor->styleSetBack(STYLE_LINENUMBER, 0xE4E4E4);",
                f"editor->styleSetBack(STYLE_LINENUMBER, {bgr(p['base01'])});",
            ),
            (
                "editor->styleSetFore(STYLE_BRACELIGHT, 0x0000FF);",
                f"editor->styleSetFore(STYLE_BRACELIGHT, {bgr(p['base0D'])});",
            ),
            (
                "editor->styleSetBack(STYLE_BRACELIGHT, 0xFFFFFF);",
                f"editor->styleSetBack(STYLE_BRACELIGHT, {bgr(p['base02'])});",
            ),
            (
                "editor->styleSetFore(STYLE_BRACEBAD, 0x000080);",
                f"editor->styleSetFore(STYLE_BRACEBAD, {bgr(p['base08'])});",
            ),
            (
                "editor->styleSetBack(STYLE_BRACEBAD, 0xFFFFFF);",
                f"editor->styleSetBack(STYLE_BRACEBAD, {bgr(p['base02'])});",
            ),
            (
                "editor->styleSetFore(STYLE_INDENTGUIDE, 0xC0C0C0);",
                f"editor->styleSetFore(STYLE_INDENTGUIDE, {bgr(p['base02'])});",
            ),
            (
                "editor->styleSetBack(STYLE_INDENTGUIDE, 0xFFFFFF);",
                f"editor->styleSetBack(STYLE_INDENTGUIDE, {bgr(p['base00'])});",
            ),
        ],
    )


def patch_lua_console(path, p):
    replace_exact(
        path,
        [
            (
                "editor->styleSetFore(STYLE_DEFAULT, 0x000000);",
                f"editor->styleSetFore(STYLE_DEFAULT, {bgr(p['base05'])});",
            ),
            (
                "editor->styleSetBack(STYLE_DEFAULT, 0xFFFFFF);",
                f"editor->styleSetBack(STYLE_DEFAULT, {bgr(p['base00'])});",
            ),
        ],
    )


def patch_stylesheet(path, p):
    path.write_text(
        f"""QStatusBar {{
    border-top: 1px solid {css(p['base02'])};
}}

ads--CDockWidgetTab ads--CElidingLabel {{
    color: {css(p['base05'])};
}}

ads--CDockWidgetTab {{
    background: {css(p['base01'])};
    margin-top: 2px;
    border-left: 1px solid {css(p['base02'])};
    border-top: 2px solid {css(p['base02'])};
    border-right: 1px solid {css(p['base02'])};
    padding: 2px 2px 0px 2px;
    border-top-left-radius: 2px;
    border-top-right-radius: 2px;
}}

ads--CDockWidgetTab[activeTab="true"] {{
    background: {css(p['base00'])};
    border-top: 4px solid {css(p['base0E'])};
    padding-bottom: 2px;
    margin-top: 1px;
}}

ads--CDockWidgetTab[focused="true"] {{
    background: {css(p['base00'])};
    border-top: 4px solid {css(p['base0D'])};
    padding-bottom: 2px;
    margin-top: 1px;
}}

ads--CDockWidgetTab:hover[activeTab="false"] {{
    background: {css(p['base02'])};
}}

ads--CDockAreaTitleBar {{
    background: transparent;
    border-bottom: 1px solid {css(p['base02'])};
    padding-bottom: 0px;
}}

ads--CDockWidgetTab[activeTab="false"] QLabel {{
    color: {css(p['base04'])};
}}

#tabCloseButton {{
    background: transparent;
    margin-bottom: 1px;
    margin-left: 4px;
    border: none;
    padding: 0px -2px;
}}

#tabCloseButton:hover {{
    border: 1px solid {css(p['base08'])};
    background-color: {css(p['base08'])};
    color: {css(p['base00'])};
}}

#tabCloseButton:pressed {{
    background: {css(p['base08'])};
}}

#QuickFindWidget {{
    border-left: 1px solid {css(p['base02'])};
    border-right: 1px solid {css(p['base02'])};
    border-bottom: 3px solid {css(p['base0D'])};
    background: palette(window);
}}
"""
    )


def main():
    palette = parse_palette(json.loads(Path(sys.argv[1]).read_text()))
    src = Path(sys.argv[2])

    for path in (src / "languages").glob("*.lua"):
        text = path.read_text()
        patched = rewrite_lua(text, "fgColor", foreground, palette)
        patched = rewrite_lua(patched, "bgColor", background, palette)
        path.write_text(patched)

    patch_editor_manager(src / "EditorManager.cpp", palette)
    patch_lua_console(src / "docks" / "LuaConsoleDock.cpp", palette)
    patch_stylesheet(src / "stylesheets" / "npp.css", palette)


if __name__ == "__main__":
    main()
