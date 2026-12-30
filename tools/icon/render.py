"""Turns the two drawings of the icon into the files that are used (stdlib and Microsoft Edge).

Usage: python tools/icon/render.py
icon-small.svg -> Media/icon.tga, for the game: the minimap button and the AddOns list.
icon-large.svg -> tools/icon/curseforge.png, uploaded by hand to the project page.
"""
import pathlib
import struct
import subprocess
import tempfile
import zlib

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
DRAWN = 512  # both drawings, in pixels
GAME = 64  # the client wants a power of two
SIGNATURE = b"\x89PNG\r\n\x1a\n"


def draw(svg, folder):
    """The picture of an SVG as rows of RGBA bytes."""
    page, shot = folder / "page.html", folder / "shot.png"
    page.write_text(f'<body style="margin:0"><img src="{svg.as_uri()}" width="{DRAWN}">', encoding="utf-8")
    subprocess.run(
        [EDGE, "--headless=new", "--disable-gpu", f"--user-data-dir={folder / 'profile'}", "--hide-scrollbars",
         "--default-background-color=00000000", "--window-size=700,700", f"--screenshot={shot}", page.as_uri()],
        check=True, capture_output=True, timeout=60)
    return [row[:DRAWN * 4] for row in read_png(shot.read_bytes())[:DRAWN]]


def read_png(data):
    """Rows of RGBA bytes. Only what Edge writes: 8 bits a channel, not interlaced."""
    at, packed = len(SIGNATURE), b""
    while at < len(data):
        size, kind = struct.unpack(">I4s", data[at:at + 8])
        body = data[at + 8:at + 8 + size]
        at += size + 12
        if kind == b"IHDR":
            width, height, depth, colour, _, _, interlaced = struct.unpack(">IIBBBBB", body)
            if depth != 8 or colour not in (2, 6) or interlaced:
                raise SystemExit("render: unexpected kind of PNG")
        elif kind == b"IDAT":
            packed += body
    n = 4 if colour == 6 else 3
    raw, stride, rows, above = zlib.decompress(packed), width * n, [], bytes(width * n)
    for y in range(height):
        start = y * (stride + 1)
        above = unfilter(raw[start], bytearray(raw[start + 1:start + 1 + stride]), above, n)
        rows.append(bytes(above) if n == 4 else b"".join(above[i:i + 3] + b"\xff" for i in range(0, stride, 3)))
    return rows


def unfilter(kind, row, above, n):
    for i in range(len(row)):
        left, up, corner = row[i - n] if i >= n else 0, above[i], above[i - n] if i >= n else 0
        if kind == 1:
            row[i] = (row[i] + left) & 255
        elif kind == 2:
            row[i] = (row[i] + up) & 255
        elif kind == 3:
            row[i] = (row[i] + (left + up) // 2) & 255
        elif kind == 4:
            guess = left + up - corner
            near = min((abs(guess - left), 0, left), (abs(guess - up), 1, up), (abs(guess - corner), 2, corner))
            row[i] = (row[i] + near[2]) & 255
    return row


def shrink(rows, size):
    """Each new pixel is the mean of the square it stands for. For a picture without holes."""
    k = len(rows) // size
    return [bytes(sum(rows[y * k + j][(x * k + i) * 4 + c] for j in range(k) for i in range(k)) // (k * k)
                  for x in range(size) for c in range(4)) for y in range(size)]


def png(rows):
    def part(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body))
    head = struct.pack(">IIBBBBB", len(rows[0]) // 4, len(rows), 8, 6, 0, 0, 0)
    return SIGNATURE + part(b"IHDR", head) + part(b"IDAT", zlib.compress(b"".join(b"\0" + r for r in rows), 9)) + part(b"IEND", b"")


def tga(rows):
    """Uncompressed, 32 bits, from the bottom row up, which is what the client reads."""
    head = struct.pack("<BBBHHBHHHHBB", 0, 0, 2, 0, 0, 0, 0, 0, len(rows[0]) // 4, len(rows), 32, 8)
    return head + b"".join(bytes((r[i + 2], r[i + 1], r[i], r[i + 3])) for r in reversed(rows) for i in range(0, len(r), 4))


def main():
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as name:
        folder = pathlib.Path(name)
        (ROOT / "Media" / "icon.tga").write_bytes(tga(shrink(draw(HERE / "icon-small.svg", folder), GAME)))
        (HERE / "curseforge.png").write_bytes(png(draw(HERE / "icon-large.svg", folder)))


if __name__ == "__main__":
    main()
