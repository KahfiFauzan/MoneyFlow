"""Validate the committed iOS icon and launch images without third-party packages."""
import json
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ASSETS = ROOT / "ios/Runner/Assets.xcassets"


def verify_png(path, dimension):
    data = path.read_bytes()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", f"{path}: not PNG"
    pos, image_data, size, ended = 8, bytearray(), None, False
    while pos < len(data):
        length = struct.unpack_from(">I", data, pos)[0]
        kind = data[pos+4:pos+8]
        payload = data[pos+8:pos+8+length]
        checksum = struct.unpack_from(">I", data, pos+8+length)[0]
        assert zlib.crc32(kind + payload) & 0xffffffff == checksum, f"{path}: CRC"
        if kind == b"IHDR":
            w, h, depth, color, method, filtering, interlace = struct.unpack(">IIBBBBB", payload)
            assert (w, h) == (dimension, dimension), f"{path}: incorrect size"
            assert (depth, color, method, filtering, interlace) == (8, 2, 0, 0, 0), f"{path}: must be opaque RGB"
            size = h * (1 + 3 * w)
        elif kind == b"IDAT":
            image_data.extend(payload)
        elif kind == b"tRNS":
            raise AssertionError(f"{path}: unexpected transparency")
        elif kind == b"IEND":
            ended = True
        pos += length + 12
    assert ended and size is not None
    pixels = zlib.decompress(image_data)
    assert len(pixels) == size, f"{path}: invalid decompressed image"
    for row in range(dimension):
        assert pixels[row * (1 + 3 * dimension)] in range(5), f"{path}: invalid PNG filter"
    print(f"OK: {path.relative_to(ROOT)} ({dimension}x{dimension}, RGB)")
    return data


icon_dir = ASSETS / "AppIcon.appiconset"
icons = json.loads((icon_dir / "Contents.json").read_text())["images"]
assert len(icons) == 1 and icons[0]["idiom"] == "universal"
icon = verify_png(icon_dir / icons[0]["filename"], 1024)
assert icon == verify_png(ROOT / "assets/images/moneyflow_logo.png", 1024), "Icon differs from master"
launch_dir = ASSETS / "LaunchImage.imageset"
for image in json.loads((launch_dir / "Contents.json").read_text())["images"]:
    verify_png(launch_dir / image["filename"], 88 * int(image["scale"][0]))
