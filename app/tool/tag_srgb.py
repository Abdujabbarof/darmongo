#!/usr/bin/env python3
"""PNG’ga sRGB rang belgisini qo‘shadi (sRGB + gAMA + cHRM chunk’lari, PNG 1.2 tavsiyasi).

Sabab: iOS rang profili yo‘q PNG’ni (Chromium skrinshoti, flutter_native_splash va flutter_launcher_icons
yozgan rasmlar) Display P3 deb o‘qiydi — native ochilish ekranida #4DD0E1 o‘rniga to‘yingan #00D3E4 chiqadi.
Belgisi bor faylga tegmaydi. Ishlatish: python3 tool/tag_srgb.py <fayl.png>...
"""
import struct
import sys
import zlib

SIG = b"\x89PNG\r\n\x1a\n"
COLOR_CHUNKS = {b"sRGB", b"iCCP", b"gAMA", b"cHRM"}


def chunk(kind: bytes, data: bytes) -> bytes:
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)


TAGS = (
    chunk(b"sRGB", b"\x00")  # perceptual
    + chunk(b"gAMA", struct.pack(">I", 45455))
    + chunk(b"cHRM", struct.pack(">8I", 31270, 32900, 64000, 33000, 30000, 60000, 15000, 6000))
)


def tag(path: str) -> bool:
    data = open(path, "rb").read()
    if not data.startswith(SIG):
        raise SystemExit(f"{path}: PNG emas")
    pos, ihdr_end = 8, None
    while pos < len(data):
        (n,) = struct.unpack(">I", data[pos : pos + 4])
        kind = data[pos + 4 : pos + 8]
        if kind in COLOR_CHUNKS:
            return False
        pos += 12 + n
        if kind == b"IHDR":
            ihdr_end = pos
    assert ihdr_end, f"{path}: IHDR topilmadi"
    open(path, "wb").write(data[:ihdr_end] + TAGS + data[ihdr_end:])
    return True


if __name__ == "__main__":
    changed = sum(tag(p) for p in sys.argv[1:])
    print(f"sRGB belgisi: {changed} ta fayl (jami {len(sys.argv) - 1})")
