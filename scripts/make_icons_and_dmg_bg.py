"""
Generates a 1024x1024 app icon (PNG, ICNS, ICO) and a 720x480 macOS DMG installer background.
"""

import os
import subprocess
from PIL import Image, ImageDraw, ImageFont, ImageFilter

WORKSPACE = "/Users/swastik/Documents/fall guys"
UI_DIR = os.path.join(WORKSPACE, "godot_project", "assets", "ui")
SPLASH_PATH = os.path.join(UI_DIR, "title_splash_nano.jpg")
BUILD_TMP = "/tmp/fallbeans_pack"
os.makedirs(BUILD_TMP, exist_ok=True)


def get_font(size):
    for p in [
        "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf",
        "/Library/Fonts/Arial Rounded Bold.ttf",
        "/System/Library/Fonts/SFNSRounded.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
    ]:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


def build_app_icon():
    src = Image.open(SPLASH_PATH).convert("RGBA")
    w, h = src.size
    # Crop centered square focusing on the FALL BEANS logo & beans
    sq = min(w, h)
    left = (w - sq) // 2
    top = (h - sq) // 2
    cropped = src.crop((left, top, left + sq, top + sq)).resize((1024, 1024), Image.LANCZOS)

    # Rounded macOS icon mask + glossy border
    icon = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    mask = Image.new("L", (1024, 1024), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle((28, 28, 996, 996), radius=210, fill=255)
    icon.paste(cropped, (0, 0), mask)

    draw = ImageDraw.Draw(icon)
    draw.rounded_rectangle((28, 28, 996, 996), radius=210, outline=(255, 255, 255, 240), width=22)
    draw.rounded_rectangle((46, 46, 978, 978), radius=192, outline=(250, 50, 145, 220), width=10)

    png_path = os.path.join(UI_DIR, "app_icon.png")
    icon.save(png_path)

    # Generate .ico for Windows .exe
    ico_path = os.path.join(UI_DIR, "app_icon.ico")
    icon.save(ico_path, format="ICO", sizes=[(256, 256), (128, 128), (64, 64), (48, 48), (32, 32), (16, 16)])

    # Generate .icns via iconutil for macOS .app
    iconset = os.path.join(BUILD_TMP, "AppIcon.iconset")
    os.makedirs(iconset, exist_ok=True)
    for sz in [16, 32, 64, 128, 256, 512]:
        r1 = icon.resize((sz, sz), Image.LANCZOS)
        r1.save(os.path.join(iconset, f"icon_{sz}x{sz}.png"))
        r2 = icon.resize((sz * 2, sz * 2), Image.LANCZOS)
        r2.save(os.path.join(iconset, f"icon_{sz}x{sz}@2x.png"))
    icns_path = os.path.join(UI_DIR, "app_icon.icns")
    subprocess.run(["iconutil", "-c", "icns", iconset, "-o", icns_path], check=True)
    print("Created icons:", png_path, ico_path, icns_path)


def build_dmg_background():
    W, H = 720, 480
    bg = Image.new("RGBA", (W, H), (22, 160, 245, 255))
    draw = ImageDraw.Draw(bg)

    # Candy blue -> pastel lavender vertical gradient
    for y in range(H):
        t = y / float(H - 1)
        r = int(32 + t * 215)
        g = int(165 - t * 90)
        b = int(252 - t * 40)
        draw.line([(0, y), (W, y)], fill=(r, g, b, 255))

    # Subtle diagonal polka dots / circles for Fall Guys party feel
    overlay = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    for gy in range(-20, H + 40, 64):
        for gx in range(-20, W + 40, 64):
            off = 32 if (gy // 64) % 2 else 0
            od.ellipse((gx + off - 12, gy - 12, gx + off + 12, gy + 12), fill=(255, 255, 255, 28))
    bg = Image.alpha_composite(bg, overlay)

    # Soft blurred splash header strip at top
    splash = Image.open(SPLASH_PATH).convert("RGBA").resize((W, int(W * 9 / 16)), Image.LANCZOS)
    splash_crop = splash.crop((0, 30, W, 165)).filter(ImageFilter.GaussianBlur(1))
    top_banner = Image.new("RGBA", (W, 135), (0, 0, 0, 0))
    top_banner.paste(splash_crop, (0, 0))
    # Darken slightly for crisp white text contrast
    shade = Image.new("RGBA", (W, 135), (20, 22, 62, 115))
    top_banner = Image.alpha_composite(top_banner, shade)
    bg.paste(top_banner, (0, 0))

    draw = ImageDraw.Draw(bg)
    # White divider stripe below header
    draw.rectangle((0, 132, W, 138), fill=(255, 255, 255, 245))

    # Header Title
    f_title = get_font(40)
    f_sub = get_font(18)
    f_hint = get_font(17)

    title = "FALL BEANS ROYALE"
    tb = draw.textbbox((0, 0), title, font=f_title)
    tx = (W - (tb[2] - tb[0])) // 2
    draw.text((tx + 3, 30 + 3), title, font=f_title, fill=(24, 16, 68, 220))
    draw.text((tx, 30), title, font=f_title, fill=(255, 232, 60, 255))

    sub = "Official macOS Edition  •  Controller & Keyboard Ready"
    sb = draw.textbbox((0, 0), sub, font=f_sub)
    draw.text(((W - (sb[2] - sb[0])) // 2, 84), sub, font=f_sub, fill=(255, 255, 255, 240))

    # Left & Right Drop Zone Cards (icons sit at x=190, y=280 and x=530, y=280)
    for cx in (190, 530):
        draw.rounded_rectangle((cx - 95, 185, cx + 95, 395), radius=26, fill=(255, 255, 255, 220),
                               outline=(250, 50, 145, 230), width=4)

    # Center Arrow Pill (x=360, y=280)
    draw.rounded_rectangle((310, 252, 410, 308), radius=24, fill=(250, 50, 145, 245), outline=(255, 255, 255, 255), width=4)
    # Draw crisp white arrow inside pill
    draw.rectangle((334, 274, 372, 286), fill=(255, 255, 255, 255))
    draw.polygon([(368, 263), (392, 280), (368, 297)], fill=(255, 255, 255, 255))

    # Bottom instruction pill
    hint = "Drag Fall Beans Royale to Applications to Install"
    hb = draw.textbbox((0, 0), hint, font=f_hint)
    hx = (W - (hb[2] - hb[0])) // 2
    draw.rounded_rectangle((hx - 24, 422, hx + (hb[2] - hb[0]) + 24, 460), radius=18,
                           fill=(26, 26, 64, 215), outline=(255, 255, 255, 220), width=3)
    draw.text((hx, 431), hint, font=f_hint, fill=(255, 255, 255, 255))

    dmg_bg_path = os.path.join(BUILD_TMP, "dmg_bg.png")
    bg.convert("RGB").save(dmg_bg_path)
    print("Created DMG background:", dmg_bg_path)


if __name__ == "__main__":
    build_app_icon()
    build_dmg_background()
