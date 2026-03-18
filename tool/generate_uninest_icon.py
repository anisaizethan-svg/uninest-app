#!/usr/bin/env python3

import math
import os
import struct
import subprocess
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
MASTER_ICON = ROOT / "assets" / "icons" / "uninest_app_icon.png"


def blend(dst, src, alpha):
    inv = 255 - alpha
    return (src * alpha + dst * inv) // 255


class Canvas:
    def __init__(self, size):
        self.size = size
        self.pixels = bytearray(size * size * 4)

    def _index(self, x, y):
        return (y * self.size + x) * 4

    def set_pixel(self, x, y, color, alpha=255):
        if x < 0 or y < 0 or x >= self.size or y >= self.size or alpha <= 0:
            return
        i = self._index(x, y)
        r, g, b = color
        self.pixels[i] = blend(self.pixels[i], r, alpha)
        self.pixels[i + 1] = blend(self.pixels[i + 1], g, alpha)
        self.pixels[i + 2] = blend(self.pixels[i + 2], b, alpha)
        self.pixels[i + 3] = min(255, self.pixels[i + 3] + alpha)

    def fill_background(self, color):
        for y in range(self.size):
            for x in range(self.size):
                self.set_pixel(x, y, color, 255)

    def fill_circle(self, cx, cy, radius, color, alpha=255):
        x0 = max(0, int(cx - radius))
        x1 = min(self.size - 1, int(cx + radius))
        y0 = max(0, int(cy - radius))
        y1 = min(self.size - 1, int(cy + radius))
        rr = radius * radius
        for y in range(y0, y1 + 1):
            for x in range(x0, x1 + 1):
                if (x - cx) ** 2 + (y - cy) ** 2 <= rr:
                    self.set_pixel(x, y, color, alpha)

    def fill_rounded_rect(self, x, y, w, h, radius, color, alpha=255):
        x0 = int(x)
        y0 = int(y)
        x1 = int(x + w)
        y1 = int(y + h)
        r = radius
        for py in range(max(0, y0), min(self.size, y1)):
            for px in range(max(0, x0), min(self.size, x1)):
                inside_horizontal = x0 + r <= px < x1 - r
                inside_vertical = y0 + r <= py < y1 - r
                if inside_horizontal or inside_vertical:
                    self.set_pixel(px, py, color, alpha)
                    continue

                corners = (
                    (x0 + r, y0 + r),
                    (x1 - r - 1, y0 + r),
                    (x0 + r, y1 - r - 1),
                    (x1 - r - 1, y1 - r - 1),
                )
                for cx, cy in corners:
                    if (px - cx) ** 2 + (py - cy) ** 2 <= r * r:
                        self.set_pixel(px, py, color, alpha)
                        break

    def fill_polygon(self, points, color, alpha=255):
        min_y = max(0, int(min(y for _, y in points)))
        max_y = min(self.size - 1, int(max(y for _, y in points)))

        for y in range(min_y, max_y + 1):
            intersections = []
            for i in range(len(points)):
                x1, y1 = points[i]
                x2, y2 = points[(i + 1) % len(points)]
                if y1 == y2:
                    continue
                if min(y1, y2) <= y < max(y1, y2):
                    ratio = (y - y1) / (y2 - y1)
                    intersections.append(x1 + ratio * (x2 - x1))
            intersections.sort()
            for i in range(0, len(intersections), 2):
                if i + 1 >= len(intersections):
                    break
                start = max(0, int(math.ceil(intersections[i])))
                end = min(self.size - 1, int(math.floor(intersections[i + 1])))
                for x in range(start, end + 1):
                    self.set_pixel(x, y, color, alpha)

    def save_png(self, path):
        path.parent.mkdir(parents=True, exist_ok=True)
        raw = bytearray()
        stride = self.size * 4
        for y in range(self.size):
            raw.append(0)
            start = y * stride
            raw.extend(self.pixels[start : start + stride])

        def chunk(tag, data):
            return (
                struct.pack("!I", len(data))
                + tag
                + data
                + struct.pack("!I", zlib.crc32(tag + data) & 0xFFFFFFFF)
            )

        png = bytearray(b"\x89PNG\r\n\x1a\n")
        png.extend(
            chunk(
                b"IHDR",
                struct.pack("!2I5B", self.size, self.size, 8, 6, 0, 0, 0),
            )
        )
        png.extend(chunk(b"IDAT", zlib.compress(bytes(raw), 9)))
        png.extend(chunk(b"IEND", b""))
        path.write_bytes(png)


def generate_master_icon():
    size = 1024
    canvas = Canvas(size)

    navy = (29, 64, 106)
    cream = (250, 244, 234)
    mint = (166, 225, 203)
    teal = (45, 124, 121)
    soft_navy = (24, 52, 86)

    canvas.fill_circle(size * 0.5, size * 0.53, size * 0.29, navy, 34)
    canvas.fill_circle(size * 0.52, size * 0.36, size * 0.2, mint, 28)

    roof = [
        (size * 0.24, size * 0.49),
        (size * 0.5, size * 0.23),
        (size * 0.76, size * 0.49),
        (size * 0.69, size * 0.56),
        (size * 0.5, size * 0.37),
        (size * 0.31, size * 0.56),
    ]
    canvas.fill_polygon(roof, cream, 255)
    canvas.fill_rounded_rect(
        size * 0.31, size * 0.47, size * 0.38, size * 0.27, 96, cream, 255
    )
    canvas.fill_rounded_rect(size * 0.43, size * 0.56, size * 0.14, size * 0.18, 70, teal, 255)
    canvas.fill_rounded_rect(size * 0.355, size * 0.54, size * 0.078, size * 0.105, 24, teal, 235)
    canvas.fill_rounded_rect(size * 0.567, size * 0.54, size * 0.078, size * 0.105, 24, teal, 235)

    canvas.fill_circle(size * 0.71, size * 0.31, size * 0.07, mint, 255)
    canvas.fill_circle(size * 0.71, size * 0.31, size * 0.036, soft_navy, 255)

    canvas.save_png(MASTER_ICON)


def resize_icon(src, size, dst):
    dst.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        ["/usr/bin/sips", "-z", str(size), str(size), str(src), "--out", str(dst)],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def generate_platform_icons():
    android_icons = [
        (48, ROOT / "android/app/src/main/res/mipmap-mdpi/ic_launcher.png"),
        (72, ROOT / "android/app/src/main/res/mipmap-hdpi/ic_launcher.png"),
        (96, ROOT / "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png"),
        (144, ROOT / "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png"),
        (192, ROOT / "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"),
    ]
    ios_icons = [
        (20, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png"),
        (40, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png"),
        (60, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png"),
        (29, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png"),
        (58, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png"),
        (87, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png"),
        (40, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png"),
        (80, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png"),
        (120, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png"),
        (120, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png"),
        (180, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png"),
        (76, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png"),
        (152, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png"),
        (167, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png"),
        (1024, ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"),
    ]

    for size, path in android_icons:
        resize_icon(MASTER_ICON, size, path)

    for size, path in ios_icons:
        resize_icon(MASTER_ICON, size, path)


if __name__ == "__main__":
    os.makedirs(MASTER_ICON.parent, exist_ok=True)
    generate_master_icon()
    generate_platform_icons()
    print(f"Generated icon source: {MASTER_ICON}")
