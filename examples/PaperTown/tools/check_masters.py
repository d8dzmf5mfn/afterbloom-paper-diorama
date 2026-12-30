"""Read back the fourteen RGB, single-frame masters and check their layer pixels."""
from pathlib import Path
from struct import unpack_from
from zlib import decompress
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]


def planes(path):
    raw = path.read_bytes()
    size, magic, frames, w, h, bits = unpack_from("<I5H", raw)
    frame_size, frame_magic = unpack_from("<IH", raw, 128)
    if (size, magic, frames, bits, frame_size, frame_magic) != (
            len(raw), 0xA5E0, 1, 32, len(raw)-128, 0xF1FA):
        raise ValueError(f"Unsupported master {path.name}")
    names = []
    result = {}
    pos = 144
    while pos < size:
        length, code = unpack_from("<IH", raw, pos)
        if length < 6 or pos+length > size:
            raise ValueError(f"Invalid chunk in {path.name}")
        data = raw[pos+6:pos+length]
        pos += length
        if code == 0x2004:
            name_length, = unpack_from("<H", data, 16)
            names.append(data[18:18+name_length].decode("utf-8"))
        elif code == 0x2005:
            index, x, y, opacity, mode = unpack_from("<HhhBH", data)
            if opacity != 255 or mode not in (0, 2):
                raise ValueError(f"Unexpected cel {path.name}")
            cw, ch = unpack_from("<HH", data, 16)
            pixels = decompress(data[20:]) if mode == 2 else data[20:]
            sheet = Image.new("RGBA", (w,h))
            sheet.paste(Image.frombytes("RGBA", (cw,ch), pixels), (x,y))
            result[names[index]] = sheet
    if len(result) != len(names):
        raise ValueError(f"Missing layer in {path.name}")
    return result


def check(out):
    inputs = ROOT/"aseprite/iso"
    originals = sorted(inputs.rglob("*.aseprite"))
    if len(originals) != 14:
        raise ValueError("Expected fourteen masters")
    count = 0
    for path in originals:
        expected = planes(path)
        actual = planes(out/"aseprite/iso"/path.relative_to(inputs))
        if list(expected) != list(actual):
            raise ValueError(f"Layer names or order changed in {path.name}")
        for name, image in expected.items():
            copy = actual[name]
            if image.size != copy.size or image.tobytes() != copy.tobytes():
                raise ValueError(f"Layer differs in {path.name} / {name}")
            count += 1
    print(f"PASS  {count} master layers checked against the packaged references")


if __name__ == "__main__":
    import sys
    check(Path(sys.argv[1]))
