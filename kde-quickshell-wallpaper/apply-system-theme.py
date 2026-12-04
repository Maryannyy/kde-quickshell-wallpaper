#!/usr/bin/env python3
import json
import os
import subprocess
import sys


def hex_to_rgb(hex_str: str) -> str:
    h = hex_str.lstrip("#")
    if len(h) != 6:
        return "255,255,255"
    r, g, b = int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
    return f"{r},{g},{b}"


def get_color(colors: dict, key: str, fallback: str) -> str:
    entry = colors.get(key)
    if isinstance(entry, dict):
        d = entry.get("default")
        if isinstance(d, dict) and "color" in d:
            return d["color"]
    return fallback


def build_kde_colors(colors: dict, scheme_name: str, mode: str) -> str:
    is_light = mode == "light"

    primary = get_color(colors, "primary", "#89b4fa")
    on_primary = get_color(colors, "on_primary", "#11111b")
    primary_container = get_color(colors, "primary_container", "#3d4279")
    on_primary_container = get_color(colors, "on_primary_container", "#e0e0ff")
    secondary = get_color(colors, "secondary", "#cba6f7")
    tertiary = get_color(colors, "tertiary", "#f5c2e7")
    on_tertiary = get_color(colors, "on_tertiary", "#5e3c53")
    error = get_color(colors, "error", "#ffb4ab")
    on_error = get_color(colors, "on_error", "#690005")

    surface = get_color(colors, "surface", "#fdf8fd" if is_light else "#131318")
    surface_dim = get_color(colors, "surface_dim", "#ddd8e0" if is_light else "#131318")
    surface_container_low = get_color(colors, "surface_container_low", "#f7f2fa" if is_light else "#1b1b21")
    surface_container = get_color(colors, "surface_container", "#f1ecf4" if is_light else "#1f1f25")
    surface_container_high = get_color(colors, "surface_container_high", "#ebe6ee" if is_light else "#2a292f")
    surface_container_highest = get_color(colors, "surface_container_highest", "#e5e1e9" if is_light else "#35343a")

    on_surface = get_color(colors, "on_surface", "#1c1b20" if is_light else "#e4e1e9")
    on_surface_variant = get_color(colors, "on_surface_variant", "#47464f" if is_light else "#c7c5d0")
    outline = get_color(colors, "outline", "#787680" if is_light else "#918f9a")

    c_primary = hex_to_rgb(primary)
    c_on_primary = hex_to_rgb(on_primary)
    c_prim_cont = hex_to_rgb(primary_container)
    c_on_prim_cont = hex_to_rgb(on_primary_container)
    c_secondary = hex_to_rgb(secondary)
    c_tertiary = hex_to_rgb(tertiary)
    c_on_tertiary = hex_to_rgb(on_tertiary)
    c_error = hex_to_rgb(error)
    c_on_error = hex_to_rgb(on_error)
    c_surf = hex_to_rgb(surface)
    c_surf_dim = hex_to_rgb(surface_dim)
    c_surf_low = hex_to_rgb(surface_container_low)
    c_surf_cont = hex_to_rgb(surface_container)
    c_surf_high = hex_to_rgb(surface_container_high)
    c_surf_highest = hex_to_rgb(surface_container_highest)
    c_on_surf = hex_to_rgb(on_surface)
    c_on_surf_var = hex_to_rgb(on_surface_variant)
    c_outline = hex_to_rgb(outline)

    return f"""[KDE]
contrast=4

[General]
ColorScheme={scheme_name}
Name={scheme_name}

[ColorEffects:Disabled]
Color={c_surf_dim}
ColorAmount=0
ColorEffect=0
ContrastAmount=0.65
ContrastEffect=1
IntensityAmount=0.1
IntensityEffect=2

[ColorEffects:Inactive]
ChangeSelectionColor=true
Color={c_outline}
ColorAmount=0.025
ColorEffect=2
ContrastAmount=0.1
ContrastEffect=2
Enable=false
IntensityAmount=0
IntensityEffect=0

[Colors:Button]
BackgroundAlternate={c_surf_low}
BackgroundNormal={c_surf_high}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:Complementary]
BackgroundAlternate={c_surf_low}
BackgroundNormal={c_surf}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:Header]
BackgroundAlternate={c_surf}
BackgroundNormal={c_surf_cont}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:Header][Inactive]
BackgroundAlternate={c_surf_cont}
BackgroundNormal={c_surf}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:Selection]
BackgroundAlternate={c_surf_low}
BackgroundNormal={c_primary}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_on_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_on_error}
ForegroundNeutral={c_on_tertiary}
ForegroundNormal={c_on_primary}
ForegroundPositive={c_on_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:Tooltip]
BackgroundAlternate={c_surf}
BackgroundNormal={c_surf_high}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:View]
BackgroundAlternate={c_surf_cont}
BackgroundNormal={c_surf}
DecorationFocus={c_primary}
DecorationHover={c_prim_cont}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[Colors:Window]
BackgroundAlternate={c_surf_highest}
BackgroundNormal={c_surf_cont}
DecorationFocus={c_primary}
DecorationHover={c_primary}
ForegroundActive={c_primary}
ForegroundInactive={c_on_surf_var}
ForegroundLink={c_secondary}
ForegroundNegative={c_error}
ForegroundNeutral={c_tertiary}
ForegroundNormal={c_on_surf}
ForegroundPositive={c_tertiary}
ForegroundVisited={c_on_prim_cont}

[WM]
activeBackground={c_prim_cont}
activeBlend={c_on_prim_cont}
activeForeground={c_on_prim_cont}
inactiveBackground={c_surf_cont}
inactiveBlend={c_on_surf_var}
inactiveForeground={c_on_surf_var}
"""


def build_gtk_css(colors: dict, mode: str) -> str:
    is_light = mode == "light"
    primary = get_color(colors, "primary", "#89b4fa")
    on_primary = get_color(colors, "on_primary", "#11111b")
    error = get_color(colors, "error", "#ffb4ab")
    on_error = get_color(colors, "on_error", "#690005")
    surface = get_color(colors, "surface", "#fdf8fd" if is_light else "#131318")
    surface_cont = get_color(colors, "surface_container", "#f1ecf4" if is_light else "#1f1f25")
    surface_high = get_color(colors, "surface_container_high", "#ebe6ee" if is_light else "#2a292f")
    on_surface = get_color(colors, "on_surface", "#1c1b20" if is_light else "#e4e1e9")

    return f"""/* Generated by Wallpicker Matugen */
@define-color accent_color {primary};
@define-color accent_bg_color {primary};
@define-color accent_fg_color {on_primary};
@define-color destructive_bg_color {error};
@define-color destructive_fg_color {on_error};
@define-color error_bg_color {error};
@define-color error_fg_color {on_error};
@define-color window_bg_color {surface};
@define-color window_fg_color {on_surface};
@define-color view_bg_color {surface};
@define-color view_fg_color {on_surface};
@define-color headerbar_bg_color {surface_cont};
@define-color headerbar_fg_color {on_surface};
@define-color headerbar_backdrop_color @window_bg_color;
@define-color popover_bg_color {surface_high};
@define-color popover_fg_color {on_surface};
@define-color card_bg_color {surface_cont};
@define-color card_fg_color {on_surface};
@define-color sidebar_bg_color {surface_cont};
@define-color sidebar_fg_color {on_surface};
@define-color dialog_bg_color {surface_cont};
@define-color dialog_fg_color {on_surface};
"""


def update_gtk_dir(config_dir: str, css_content: str) -> None:
    os.makedirs(config_dir, exist_ok=True)
    target_css = os.path.join(config_dir, "wallpicker-matugen.css")
    with open(target_css, "w", encoding="utf-8") as f:
        f.write(css_content)

    gtk_css = os.path.join(config_dir, "gtk.css")
    import_line = '@import url("wallpicker-matugen.css");'
    existing = ""
    if os.path.exists(gtk_css):
        with open(gtk_css, "r", encoding="utf-8") as f:
            existing = f.read()
    if import_line not in existing:
        sep = "" if (existing == "" or existing.endswith("\n")) else "\n"
        with open(gtk_css, "w", encoding="utf-8") as f:
            f.write(existing + sep + import_line + "\n")


def main() -> int:
    if len(sys.argv) < 2:
        return 1
    colors_json_path = sys.argv[1]
    mode = sys.argv[2] if len(sys.argv) > 2 else "dark"

    if not os.path.exists(colors_json_path):
        return 1

    with open(colors_json_path, "r", encoding="utf-8") as f:
        data = json.load(f)
    colors = data.get("colors", {})
    if not colors:
        return 1

    home = os.path.expanduser("~")

    # 1. KDE Plasma color scheme (alternate A/B so plasma-apply-colorscheme always reloads live)
    kdeglobals = os.path.join(home, ".config", "kdeglobals")
    current_scheme = ""
    if os.path.exists(kdeglobals):
        with open(kdeglobals, "r", encoding="utf-8", errors="ignore") as f:
            for line in f:
                if line.startswith("ColorScheme="):
                    current_scheme = line.split("=", 1)[1].strip()
                    break

    next_scheme = "WallpickerMatugenB" if current_scheme == "WallpickerMatugenA" else "WallpickerMatugenA"
    schemes_dir = os.path.join(home, ".local", "share", "color-schemes")
    os.makedirs(schemes_dir, exist_ok=True)
    scheme_path = os.path.join(schemes_dir, f"{next_scheme}.colors")
    with open(scheme_path, "w", encoding="utf-8") as f:
        f.write(build_kde_colors(colors, next_scheme, mode))

    # Ensure Plasma panel/dock theme uses adaptive Breeze ("default") so panels & docks recolor!
    plasmarc = os.path.join(home, ".config", "plasmarc")
    cur_plasma_theme = ""
    if os.path.exists(plasmarc):
        with open(plasmarc, "r", encoding="utf-8", errors="ignore") as f:
            for line in f:
                if line.startswith("name="):
                    cur_plasma_theme = line.split("=", 1)[1].strip()
                    break
    if cur_plasma_theme != "default":
        subprocess.run(
            ["kwriteconfig6", "--file", "plasmarc", "--group", "Theme", "--key", "name", "default"],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )

    subprocess.run(
        ["plasma-apply-colorscheme", next_scheme],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
    )

    # 2. GTK 3 & GTK 4
    gtk_css = build_gtk_css(colors, mode)
    update_gtk_dir(os.path.join(home, ".config", "gtk-3.0"), gtk_css)
    update_gtk_dir(os.path.join(home, ".config", "gtk-4.0"), gtk_css)

    # 3. GNOME/GTK dark/light preference
    gsettings_val = "prefer-light" if mode == "light" else "prefer-dark"
    subprocess.run(
        ["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", gsettings_val],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
    )

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
