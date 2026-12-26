import math
import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

OUT_DIR = "/Users/swastik/Documents/fall guys/godot_project/assets/ui"
os.makedirs(OUT_DIR, exist_ok=True)


def load_font(candidates, size):
    for p in candidates:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except Exception:
                pass
    return ImageFont.load_default()


FONT_BLACK = [
    "/System/Library/Fonts/Supplemental/Arial Black.ttf",
    "/System/Library/Fonts/SFNSRounded.ttf",
    "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf",
]
FONT_ROUNDED = [
    "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf",
    "/System/Library/Fonts/SFNSRounded.ttf",
    "/System/Library/Fonts/Supplemental/Arial Black.ttf",
]


def draw_text_outlined(draw, pos, text, font, fill, outline_col, outline_w=6, shadow_col=None, shadow_off=(0, 8), anchor="lt"):
    x, y = pos
    if shadow_col is not None:
        draw.text((x + shadow_off[0], y + shadow_off[1]), text, font=font, fill=shadow_col, anchor=anchor)
    for dx in range(-outline_w, outline_w + 1):
        for dy in range(-outline_w, outline_w + 1):
            if dx * dx + dy * dy <= outline_w * outline_w:
                draw.text((x + dx, y + dy), text, font=font, fill=outline_col, anchor=anchor)
    draw.text((x, y), text, font=font, fill=fill, anchor=anchor)


def draw_alpha_poly(base, poly, fill):
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).polygon(poly, fill=fill)
    return Image.alpha_composite(base, layer)


def draw_alpha_rect(base, rect, fill):
    layer = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rectangle(rect, fill=fill)
    return Image.alpha_composite(base, layer)


def make_lobby_logo():
    # 2x supersample for crisp anti-aliased edges
    W, H = 960, 540
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    f_fall = load_font(FONT_BLACK, 200)
    f_beans = load_font(FONT_BLACK, 138)
    f_season = load_font(FONT_BLACK, 64)

    # FALL (cyan with white trim & subtle deep teal shadow)
    draw_text_outlined(
        d, (W // 2, 132), "FALL", f_fall,
        fill=(48, 224, 255, 255),
        outline_col=(255, 255, 255, 255),
        outline_w=10,
        shadow_col=(18, 125, 175, 255),
        shadow_off=(4, 14),
        anchor="mm",
    )

    # Mini white bean face centered inside the 'A' of FALL
    bx, by = W // 2 - 74, 148
    d.rounded_rectangle([bx - 28, by - 36, bx + 28, by + 36], radius=26, fill=(255, 245, 250, 255), outline=(22, 140, 185, 255), width=4)
    d.rounded_rectangle([bx - 14, by - 14, bx - 4, by + 10], radius=5, fill=(25, 24, 34, 255))
    d.rounded_rectangle([bx + 4, by - 14, bx + 14, by + 10], radius=5, fill=(25, 24, 34, 255))

    # BEANS (magenta-pink with white trim & deep plum shadow)
    draw_text_outlined(
        d, (W // 2, 305), "BEANS", f_beans,
        fill=(252, 46, 132, 255),
        outline_col=(255, 255, 255, 255),
        outline_w=9,
        shadow_col=(165, 16, 78, 255),
        shadow_off=(4, 12),
        anchor="mm",
    )

    # SEASON 1 (pure bright white with subtle golden-brown drop shadow matching screenshot)
    draw_text_outlined(
        d, (W // 2, 434), "SEASON 1", f_season,
        fill=(255, 255, 255, 255),
        outline_col=(182, 112, 0, 200),
        outline_w=5,
        shadow_col=(140, 82, 0, 210),
        shadow_off=(3, 7),
        anchor="mm",
    )

    img = img.resize((480, 270), Image.Resampling.LANCZOS)
    img.save(os.path.join(OUT_DIR, "lobby_logo.png"))


def make_nameplate():
    W, H = 760, 168
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    pad = 14
    bw, bh = W - 36, H - 30

    # Offset hard black drop shadow matching Season 1 nameplate
    d.rounded_rectangle([pad + 10, pad + 12, pad + bw + 10, pad + bh + 12], radius=24, fill=(18, 16, 26, 235))

    # Card base mask for chevron stripes
    card = Image.new("RGBA", (bw, bh), (38, 198, 238, 255))
    cd_layer = Image.new("RGBA", (bw, bh), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cd_layer)

    # Diagonal chevron / zigzag stripes texture inside cyan nameplate
    step = 44
    for sx in range(-bh * 2, bw + bh * 2, step):
        pts1 = [(sx, 0), (sx + 18, 0), (sx + 18 - bh * 0.45, bh * 0.5), (sx + 18, bh), (sx, bh), (sx - bh * 0.45, bh * 0.5)]
        cd.polygon(pts1, fill=(78, 224, 252, 130))
        pts2 = [(sx + 24, 0), (sx + 30, 0), (sx + 30 - bh * 0.45, bh * 0.5), (sx + 30, bh), (sx + 24, bh), (sx + 24 - bh * 0.45, bh * 0.5)]
        cd.polygon(pts2, fill=(255, 255, 255, 55))

    card = Image.alpha_composite(card, cd_layer)
    card = draw_alpha_rect(card, [0, 0, bw, int(bh * 0.36)], fill=(255, 255, 255, 34))

    mask = Image.new("L", (bw, bh), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0, 0, bw, bh], radius=22, fill=255)
    img.paste(card, (pad, pad), mask)

    # Crisp white outer border
    d.rounded_rectangle([pad, pad, pad + bw, pad + bh], radius=22, outline=(255, 255, 255, 255), width=8)

    # Golden Crown emblem on the left with sparkle lines
    cx, cy = pad + 82, pad + bh // 2 + 4
    crown_pts = [
        (cx - 34, cy + 20),
        (cx - 42, cy - 16),
        (cx - 18, cy + 2),
        (cx, cy - 28),
        (cx + 18, cy + 2),
        (cx + 42, cy - 16),
        (cx + 34, cy + 20),
    ]
    d.polygon([(x + 3, y + 4) for x, y in crown_pts], fill=(16, 120, 165, 190))
    d.polygon(crown_pts, fill=(255, 214, 42, 255), outline=(255, 246, 160, 255))
    d.rounded_rectangle([cx - 32, cy + 16, cx + 32, cy + 26], radius=4, fill=(240, 168, 12, 255))
    for ang in [-2.4, -1.7, -0.8, 0.2]:
        r1, r2 = 46, 56
        d.line(
            [(cx + math.cos(ang) * r1, cy + math.sin(ang) * r1), (cx + math.cos(ang) * r2, cy + math.sin(ang) * r2)],
            fill=(255, 255, 255, 210), width=4
        )

    img = img.resize((380, 84), Image.Resampling.LANCZOS)
    img.save(os.path.join(OUT_DIR, "lobby_nameplate.png"))


def make_play_button(filename, hover=False):
    # Match exact Fall Guys Season 1 hot-pink slanted PLAY! banner with halftone dots & black shadow
    W, H = 880, 200
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    slant = 28
    L, R = 28, W - 26
    T, B = 14, H - 24
    poly = [(L + slant, T), (R, T), (R - slant, B), (L, B)]

    # Hard dark shadow offset down
    shadow_poly = [(x + 4, y + 12) for (x, y) in poly]
    d.polygon(shadow_poly, fill=(18, 16, 26, 235))

    # Inner halftone texture canvas (properly alpha-composited)
    inner = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    base_pink = (255, 48, 128, 255) if hover else (246, 28, 108, 255)
    dark_pink = (212, 12, 86, 255) if hover else (188, 10, 74, 255)
    ImageDraw.Draw(inner).polygon(poly, fill=base_pink)

    # Subtle glossy sheen on upper half via alpha_composite
    inner = draw_alpha_poly(
        inner,
        [(L + slant, T), (R, T), (R - slant // 2, (T + B) // 2), (L + slant // 2, (T + B) // 2)],
        fill=(255, 118, 174, 65) if hover else (255, 96, 158, 48),
    )

    # Halftone dots pattern on left & right sections
    dot_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    dd = ImageDraw.Draw(dot_layer)
    spacing = 24
    for gx in range(L, R, spacing):
        edge_dist = min((gx - L) / 260.0, (R - gx) / 260.0)
        alpha = int(max(0.0, min(1.0, 1.15 - edge_dist)) * 175)
        if alpha < 12:
            continue
        rad = 6.5 * (0.55 + 0.45 * (alpha / 175.0))
        row_idx = 0
        for gy in range(T + 10, B - 6, spacing):
            ox = (spacing // 2) if (row_idx % 2 == 1) else 0
            cx = gx + ox
            dd.ellipse([cx - rad, gy - rad, cx + rad, gy + rad], fill=(dark_pink[0], dark_pink[1], dark_pink[2], alpha))
            row_idx += 1

    pmask = Image.new("L", (W, H), 0)
    ImageDraw.Draw(pmask).polygon(poly, fill=255)
    inner = Image.alpha_composite(inner, dot_layer)
    img.paste(inner, (0, 0), pmask)

    # Crisp thick white border
    d.line(poly + [poly[0]], fill=(255, 255, 255, 255), width=10, joint="curve")

    # PlayStation-style dark circular Cross [X] icon on the left side
    ix, iy = 152, (T + B) // 2
    ir = 42
    d.ellipse([ix - ir, iy - ir, ix + ir, iy + ir], fill=(42, 44, 54, 255), outline=(28, 30, 38, 255), width=4)
    d.arc([ix - ir + 4, iy - ir + 4, ix + ir - 4, iy + ir - 4], 200, 340, fill=(105, 112, 128, 160), width=3)
    xr = 17
    d.line([(ix - xr, iy - xr), (ix + xr, iy + xr)], fill=(128, 186, 255, 255), width=8)
    d.line([(ix - xr, iy + xr), (ix + xr, iy - xr)], fill=(128, 186, 255, 255), width=8)

    # Giant chunky white PLAY! lettering
    f_play = load_font(FONT_BLACK, 108)
    draw_text_outlined(
        d, (W // 2 + 64, (T + B) // 2 - 2), "PLAY!", f_play,
        fill=(255, 255, 255, 255),
        outline_col=(186, 12, 74, 210),
        outline_w=5,
        shadow_col=(145, 8, 56, 230),
        shadow_off=(0, 8),
        anchor="mm",
    )

    img = img.resize((440, 100), Image.Resampling.LANCZOS)
    img.save(os.path.join(OUT_DIR, filename))


def make_small_icons():
    # 1. Green Triangle (Invite Players) icon inside dark circle
    S = 96
    inv = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(inv)
    d.ellipse([8, 8, S - 8, S - 8], fill=(38, 42, 52, 255), outline=(255, 255, 255, 220), width=4)
    cx, cy = S // 2, S // 2 + 2
    tri = [(cx, cy - 22), (cx + 21, cy + 16), (cx - 21, cy + 16)]
    d.line(tri + [tri[0]], fill=(84, 232, 168, 255), width=7, joint="curve")
    inv.resize((48, 48), Image.Resampling.LANCZOS).save(os.path.join(OUT_DIR, "lobby_invite_icon.png"))

    # 2. Gold Crown icon for top-right pill
    cr = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(cr)
    pts = [(16, 72), (10, 28), (34, 48), (48, 16), (62, 48), (86, 28), (80, 72)]
    d.polygon(pts, fill=(255, 214, 42, 255), outline=(210, 140, 10, 255))
    d.rounded_rectangle([16, 68, 80, 80], radius=4, fill=(235, 165, 16, 255))
    cr.resize((44, 44), Image.Resampling.LANCZOS).save(os.path.join(OUT_DIR, "lobby_crown_icon.png"))

    # 3. Purple Kudos coin icon for top-right pill
    kd = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(kd)
    d.ellipse([10, 10, S - 10, S - 10], fill=(154, 62, 218, 255), outline=(206, 134, 255, 255), width=6)
    f_k = load_font(FONT_BLACK, 52)
    draw_text_outlined(d, (S // 2, S // 2 + 2), "K", f_k, (255, 255, 255, 255), (108, 32, 165, 255), outline_w=3, shadow_col=None, anchor="mm")
    kd.resize((44, 44), Image.Resampling.LANCZOS).save(os.path.join(OUT_DIR, "lobby_kudos_icon.png"))

    # 4. Pink Hexagon Level Badge for SEASON PROGRESS
    hx = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    d = ImageDraw.Draw(hx)
    hpts = []
    for k in range(6):
        ang = math.radians(60 * k - 30)
        hpts.append((64 + math.cos(ang) * 52, 64 + math.sin(ang) * 52))
    d.polygon([(x + 3, y + 5) for x, y in hpts], fill=(20, 18, 32, 235))
    d.polygon(hpts, fill=(244, 34, 132, 255))
    d.line(hpts + [hpts[0]], fill=(255, 255, 255, 255), width=8, joint="curve")
    hx.resize((64, 64), Image.Resampling.LANCZOS).save(os.path.join(OUT_DIR, "lobby_level_hex.png"))


def make_podium_textures():
    # Generate seamless UV radial pleated cushion texture & normal map for the Season 1 pink inflatable podium!
    S = 512
    albedo = Image.new("RGB", (S, S))
    normal = Image.new("RGB", (S, S))
    apx = albedo.load()
    npx = normal.load()

    pleats = 26.0
    for y in range(S):
        for x in range(S):
            u = (x / (S - 1)) * 2.0 - 1.0
            v = (y / (S - 1)) * 2.0 - 1.0
            r = math.hypot(u, v)
            ang = math.atan2(v, u)

            # Pleat intensity fades near center and strengthens near outer edge of inflatable cushion
            edge_w = max(0.0, min(1.0, (r - 0.34) / 0.48))
            wave = math.cos(ang * pleats)
            seam_crease = pow(max(0.0, 0.5 - 0.5 * wave), 1.6) * edge_w

            # Concentric stitched seam ring near rim (r ~ 0.72)
            ring = math.exp(-((r - 0.72) ** 2) / 0.0012)

            # Color: glossy neon hot-pink / magenta-violet with subtle crease darkening + glossy center
            shade = 1.0 - 0.24 * seam_crease - 0.14 * ring + 0.08 * max(0.0, 1.0 - r * 1.1)
            cr = int(max(0, min(255, 248 * shade)))
            cg = int(max(0, min(255, (48 + 26 * max(0.0, 1.0 - r)) * shade)))
            cb = int(max(0, min(255, 224 * shade)))
            apx[x, y] = (cr, cg, cb)

            # Tangent-space normal perturbation for radial cushion tufts + stitched seam
            if r > 0.001:
                tx = -v / r
                ty = u / r
                rx = u / r
                ry = v / r
            else:
                tx, ty, rx, ry = 0.0, 0.0, 0.0, 0.0

            d_ang = math.sin(ang * pleats) * 0.42 * edge_w
            d_rad = ((r - 0.72) / 0.03) * ring * 0.55
            nx = d_ang * tx + d_rad * rx
            ny = d_ang * ty + d_rad * ry
            nz = math.sqrt(max(0.1, 1.0 - nx * nx - ny * ny))
            npx[x, y] = (
                int(max(0, min(255, (nx * 0.5 + 0.5) * 255))),
                int(max(0, min(255, (ny * 0.5 + 0.5) * 255))),
                int(max(0, min(255, (nz * 0.5 + 0.5) * 255))),
            )

    albedo.save(os.path.join(OUT_DIR, "podium_pleat_albedo.png"))
    normal.save(os.path.join(OUT_DIR, "podium_pleat_normal.png"))


if __name__ == "__main__":
    make_lobby_logo()
    make_nameplate()
    make_play_button("lobby_play_normal.png", hover=False)
    make_play_button("lobby_play_hover.png", hover=True)
    make_small_icons()
    make_podium_textures()
    print("Generated all Season 1 Lobby UI & podium textures successfully.")
