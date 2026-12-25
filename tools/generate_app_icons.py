#!/usr/bin/env python3
"""Generate all Web, Android (legacy + API 26 adaptive), iOS, macOS, and in-app
icons for Telugu Panchangam from a square master artwork file.
"""

from __future__ import annotations

import math
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent


def sample_edge_color(img: Image.Image) -> tuple[int, int, int]:
    rgb = img.convert("RGB")
    w, h = rgb.size
    coords = [
        (4, 4),
        (w - 5, 4),
        (4, h - 5),
        (w - 5, h - 5),
        (w // 2, 4),
        (w // 2, h - 5),
        (4, h // 2),
        (w - 5, h // 2),
    ]
    rs, gs, bs = zip(*(rgb.getpixel(c) for c in coords))
    return (sum(rs) // len(rs), sum(gs) // len(gs), sum(bs) // len(bs))


def rounded_mask(size: int, radius_ratio: float) -> Image.Image:
    scale = 4
    big = size * scale
    mask = Image.new("L", (big, big), 0)
    draw = ImageDraw.Draw(mask)
    rad = int(round(big * radius_ratio))
    draw.rounded_rectangle((0, 0, big - 1, big - 1), radius=rad, fill=255)
    return mask.resize((size, size), Image.Resampling.LANCZOS)


def circle_mask(size: int) -> Image.Image:
    scale = 4
    big = size * scale
    mask = Image.new("L", (big, big), 0)
    draw = ImageDraw.Draw(mask)
    draw.ellipse((0, 0, big - 1, big - 1), fill=255)
    return mask.resize((size, size), Image.Resampling.LANCZOS)


def compose_safe_zone(
    master: Image.Image,
    canvas_size: int,
    inner_scale: float,
    bg_rgb: tuple[int, int, int],
) -> Image.Image:
    """Places master centered inside canvas_size at inner_scale with feathered
    radial blending into bg_rgb so adaptive/maskable launchers never clip the
    golden ecliptic star ring."""
    canvas = Image.new("RGB", (canvas_size, canvas_size), bg_rgb)
    inner_px = max(1, int(round(canvas_size * inner_scale)))
    resized = master.resize((inner_px, inner_px), Image.Resampling.LANCZOS)

    # Radial feather near the square boundary of resized so corners melt into bg_rgb
    feather = Image.new("L", (inner_px, inner_px), 0)
    draw = ImageDraw.Draw(feather)
    inset = max(1, int(round(inner_px * 0.03)))
    draw.ellipse((inset, inset, inner_px - 1 - inset, inner_px - 1 - inset), fill=255)
    blur_px = max(1, int(round(inner_px * 0.045)))
    feather = feather.filter(ImageFilter.GaussianBlur(radius=blur_px))

    offset = (canvas_size - inner_px) // 2
    canvas.paste(resized, (offset, offset), feather)
    return canvas


def main() -> None:
    src_path = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else ROOT / "assets" / "icon" / "app_icon.png"
    )
    if not src_path.exists():
        raise FileNotFoundError(f"Master icon not found: {src_path}")

    master = Image.open(src_path).convert("RGB")
    if master.width != master.height:
        side = min(master.width, master.height)
        left = (master.width - side) // 2
        top = (master.height - side) // 2
        master = master.crop((left, top, left + side, top + side))

    bg_rgb = sample_edge_color(master)
    bg_hex = "#{:02X}{:02X}{:02X}".format(*bg_rgb)
    print(f"Master loaded: {master.size}, sampled edge background: {bg_hex}")

    # 1. In-app asset (512x512 full-bleed PNG)
    in_app_path = ROOT / "assets" / "icon" / "app_icon.png"
    in_app_path.parent.mkdir(parents=True, exist_ok=True)
    master.resize((512, 512), Image.Resampling.LANCZOS).save(
        in_app_path, format="PNG", optimize=True
    )

    # 2. Web favicon + PWA standard & maskable icons
    web_dir = ROOT / "web"
    # Favicon (64x64 rounded squircle so it stands out on light & dark tabs)
    fav64 = master.resize((64, 64), Image.Resampling.LANCZOS).convert("RGBA")
    fav64.putalpha(rounded_mask(64, 0.24))
    fav64.save(web_dir / "favicon.png", format="PNG", optimize=True)

    for sz in (192, 512):
        # Standard PWA icon (rounded squircle)
        std = master.resize((sz, sz), Image.Resampling.LANCZOS).convert("RGBA")
        std.putalpha(rounded_mask(sz, 0.22))
        std.save(web_dir / "icons" / f"Icon-{sz}.png", format="PNG", optimize=True)

        # Maskable PWA icon (full-bleed opaque, inner 84% safe zone)
        maskable = compose_safe_zone(master, sz, 0.86, bg_rgb)
        maskable.save(
            web_dir / "icons" / f"Icon-maskable-{sz}.png",
            format="PNG",
            optimize=True,
        )

    # 3. Android legacy mipmaps + round mipmaps + API 26 adaptive foregrounds
    res_dir = ROOT / "android" / "app" / "src" / "main" / "res"
    android_densities = {
        "mdpi": (48, 108),
        "hdpi": (72, 162),
        "xhdpi": (96, 216),
        "xxhdpi": (144, 324),
        "xxxhdpi": (192, 432),
    }
    for density, (legacy_px, adaptive_px) in android_densities.items():
        mip_dir = res_dir / f"mipmap-{density}"
        mip_dir.mkdir(parents=True, exist_ok=True)

        # Legacy rounded-square ic_launcher.png ( slight 4% margin )
        sq = Image.new("RGBA", (legacy_px, legacy_px), (0, 0, 0, 0))
        inset = max(1, int(round(legacy_px * 0.04)))
        inner = legacy_px - 2 * inset
        sq_art = master.resize((inner, inner), Image.Resampling.LANCZOS).convert("RGBA")
        sq_art.putalpha(rounded_mask(inner, 0.22))
        sq.paste(sq_art, (inset, inset), sq_art)
        sq.save(mip_dir / "ic_launcher.png", format="PNG", optimize=True)

        # Legacy circular ic_launcher_round.png
        rnd = Image.new("RGBA", (legacy_px, legacy_px), (0, 0, 0, 0))
        rnd_art = master.resize((inner, inner), Image.Resampling.LANCZOS).convert("RGBA")
        rnd_art.putalpha(circle_mask(inner))
        rnd.paste(rnd_art, (inset, inset), rnd_art)
        rnd.save(mip_dir / "ic_launcher_round.png", format="PNG", optimize=True)

        # Adaptive foreground (108dp canvas; medallion scaled to 78% so 66dp mask never clips)
        draw_dir = res_dir / f"drawable-{density}"
        draw_dir.mkdir(parents=True, exist_ok=True)
        fg_rgb = compose_safe_zone(master, adaptive_px, 0.78, bg_rgb)
        fg_rgba = fg_rgb.convert("RGBA")
        fg_rgba.save(
            draw_dir / "ic_launcher_foreground.png", format="PNG", optimize=True
        )

    # Write values/ic_launcher_background.xml & mipmap-anydpi-v26 XMLs
    values_dir = res_dir / "values"
    values_dir.mkdir(parents=True, exist_ok=True)
    (values_dir / "ic_launcher_background.xml").write_text(
        f'<?xml version="1.0" encoding="utf-8"?>\n'
        f"<resources>\n"
        f'    <color name="ic_launcher_background">{bg_hex}</color>\n'
        f"</resources>\n",
        encoding="utf-8",
    )

    anydpi_dir = res_dir / "mipmap-anydpi-v26"
    anydpi_dir.mkdir(parents=True, exist_ok=True)
    adaptive_xml = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        "</adaptive-icon>\n"
    )
    (anydpi_dir / "ic_launcher.xml").write_text(adaptive_xml, encoding="utf-8")
    (anydpi_dir / "ic_launcher_round.xml").write_text(adaptive_xml, encoding="utf-8")

    # 4. iOS AppIcon.appiconset (opaque RGB PNG matching every existing dimension)
    ios_dir = ROOT / "ios" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    ios_count = 0
    for png_path in sorted(ios_dir.glob("*.png")):
        with Image.open(png_path) as existing:
            w, h = existing.size
        assert w == h, f"Non-square iOS icon {png_path}: {w}x{h}"
        out = master.resize((w, h), Image.Resampling.LANCZOS).convert("RGB")
        out.save(png_path, format="PNG", optimize=True)
        ios_count += 1

    # 5. macOS AppIcon.appiconset (Apple Big Sur+ squircle with standard 9.5% margin)
    macos_dir = ROOT / "macos" / "Runner" / "Assets.xcassets" / "AppIcon.appiconset"
    macos_count = 0
    for png_path in sorted(macos_dir.glob("*.png")):
        with Image.open(png_path) as existing:
            w, h = existing.size
        assert w == h, f"Non-square macOS icon {png_path}: {w}x{h}"
        canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        margin = max(1, int(round(w * 0.09))) if w >= 32 else 0
        inner = w - 2 * margin
        art = master.resize((inner, inner), Image.Resampling.LANCZOS).convert("RGBA")
        art.putalpha(rounded_mask(inner, 0.225))
        canvas.paste(art, (margin, margin), art)
        canvas.save(png_path, format="PNG", optimize=True)
        macos_count += 1

    print(
        f"Generated all icons successfully: in-app=1, web=5, "
        f"android={len(android_densities) * 3} (+3 XMLs), "
        f"ios={ios_count}, macos={macos_count}"
    )


if __name__ == "__main__":
    main()
