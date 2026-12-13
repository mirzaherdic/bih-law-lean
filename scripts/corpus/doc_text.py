#!/usr/bin/env python3
"""Text of a legacy Word 97-2003 document (.doc), Python 3 standard library only.

  doc_text.py FILE.doc      prints the text, one paragraph per line

The National Assembly of RS publishes many adopted laws as .doc inside a .zip
(corpus/SOURCES.md). A .doc is an OLE compound file; the text sits in the
"WordDocument" stream and is located through the piece table (CLX) in the
"0Table"/"1Table" stream ([MS-DOC] 2.4.1). Field instructions are dropped and
their results kept; tables come out one cell per line.
"""
import struct
import sys

OLE_MAGIC = b"\xd0\xcf\x11\xe0\xa1\xb1\x1a\xe1"
FREE, END = 0xFFFFFFFF, 0xFFFFFFFE
# Bytes 0x80-0x9F of "compressed" pieces are Windows-1252, not Latin-1 ([MS-DOC] 2.4.1).
CP1252 = bytes(range(256)).decode("cp1252", errors="replace")


class Ole:
    """Minimal reader for OLE compound files (version 3 and 4)."""

    def __init__(self, raw: bytes) -> None:
        if raw[:8] != OLE_MAGIC:
            raise ValueError("not an OLE compound file")
        self.raw = raw
        self.ssize = 1 << struct.unpack_from("<H", raw, 30)[0]
        self.mini_ssize = 1 << struct.unpack_from("<H", raw, 32)[0]
        dir_start, = struct.unpack_from("<I", raw, 48)
        self.mini_cutoff, = struct.unpack_from("<I", raw, 56)
        minifat_start, = struct.unpack_from("<I", raw, 60)
        difat_start, difat_count = struct.unpack_from("<II", raw, 68)
        difat = list(struct.unpack_from("<109I", raw, 76))
        sector = difat_start
        for _ in range(difat_count):
            if sector in (FREE, END):
                break
            entries = struct.unpack_from(f"<{self.ssize // 4}I", self.sector(sector))
            difat.extend(entries[:-1])
            sector = entries[-1]
        self.fat: list[int] = []
        for s in difat:
            if s not in (FREE, END):
                self.fat.extend(struct.unpack_from(f"<{self.ssize // 4}I", self.sector(s)))
        directory = self.chain(dir_start)
        self.entries = {}
        for off in range(0, len(directory), 128):
            name_len, kind = struct.unpack_from("<HB", directory, off + 64)
            if kind == 0 or name_len < 2:
                continue
            name = directory[off:off + name_len - 2].decode("utf-16-le")
            start, size = struct.unpack_from("<II", directory, off + 116)
            self.entries[name] = (kind, start, size)
        root_kind, root_start, root_size = self.entries["Root Entry"]
        self.ministream = self.chain(root_start)[:root_size]
        self.minifat = []
        if minifat_start not in (FREE, END):
            data = self.chain(minifat_start)
            self.minifat = list(struct.unpack_from(f"<{len(data) // 4}I", data))

    def sector(self, n: int) -> bytes:
        off = (n + 1) * self.ssize
        return self.raw[off:off + self.ssize]

    def chain(self, start: int) -> bytes:
        out, seen, s = [], set(), start
        while s not in (FREE, END) and s not in seen and s < len(self.fat):
            seen.add(s)
            out.append(self.sector(s))
            s = self.fat[s]
        return b"".join(out)

    def stream(self, name: str) -> bytes:
        kind, start, size = self.entries[name]
        if size >= self.mini_cutoff:
            return self.chain(start)[:size]
        out, seen, s = [], set(), start
        while s not in (FREE, END) and s not in seen and s < len(self.minifat):
            seen.add(s)
            off = s * self.mini_ssize
            out.append(self.ministream[off:off + self.mini_ssize])
            s = self.minifat[s]
        return b"".join(out)[:size]


def doc_text(raw: bytes) -> str:
    """The document text with paragraphs separated by newlines."""
    ole = Ole(raw)
    word = ole.stream("WordDocument")
    ident, = struct.unpack_from("<H", word, 0)
    if ident != 0xA5EC:
        raise ValueError("not a Word 97-2003 document")
    flags, = struct.unpack_from("<H", word, 0x0A)
    if flags & 0x0100:
        raise ValueError("encrypted .doc is not supported")
    table = ole.stream("1Table" if flags & 0x0200 else "0Table")
    fc_clx, lcb_clx = struct.unpack_from("<II", word, 0x01A2)
    clx = table[fc_clx:fc_clx + lcb_clx]
    i = 0
    while i < len(clx) and clx[i] == 0x01:  # Prc entries (formatting), skipped
        i += 3 + struct.unpack_from("<H", clx, i + 1)[0]
    if i >= len(clx) or clx[i] != 0x02:
        raise ValueError("piece table not found")
    lcb, = struct.unpack_from("<I", clx, i + 1)
    plc = clx[i + 5:i + 5 + lcb]
    n = (lcb - 4) // 12
    cps = struct.unpack_from(f"<{n + 1}I", plc, 0)
    chars = []
    for k in range(n):
        fc, = struct.unpack_from("<I", plc, 4 * (n + 1) + 8 * k + 2)
        count = cps[k + 1] - cps[k]
        if fc & 0x40000000:
            off = (fc & ~0x40000000) // 2
            chars.append("".join(CP1252[b] for b in word[off:off + count]))
        else:
            chars.append(word[fc:fc + 2 * count].decode("utf-16-le", errors="replace"))
    return clean("".join(chars))


def clean(text: str) -> str:
    """Drop field instructions and object anchors; map Word's control characters to text."""
    out, depth, in_code = [], 0, []
    for ch in text:
        if ch == "\x13":
            depth += 1
            in_code.append(True)
        elif ch == "\x14":
            if in_code:
                in_code[-1] = False
        elif ch == "\x15":
            if in_code:
                in_code.pop()
            depth = max(0, depth - 1)
        elif in_code and in_code[-1]:
            continue
        elif ch in "\r\x07\x0c":
            out.append("\n")
        elif ch == "\x0b":
            out.append("\n")
        elif ch == "\x1e":
            out.append("-")  # non-breaking hyphen
        elif ch == "\x1f":
            continue  # optional hyphen
        elif ch == "\xa0" or ch == "\t":
            out.append(" ")
        elif ord(ch) < 0x20:
            continue  # pictures, footnote anchors and other objects
        else:
            out.append(ch)
    return "".join(out)


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__, file=sys.stderr)
        return 2
    with open(sys.argv[1], "rb") as f:
        print(doc_text(f.read()))
    return 0


if __name__ == "__main__":
    sys.exit(main())
