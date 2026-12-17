#!/usr/bin/env python3
"""Text of a legacy Word 97-2003 document (.doc), Python 3 standard library only.

  doc_text.py FILE.doc      prints the text, one paragraph per line
  doc_text.py --lists FILE.doc   the same, with Word's automatic list labels written out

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
        raw_entries = []
        for off in range(0, len(directory) - 127, 128):
            name_len, kind = struct.unpack_from("<HB", directory, off + 64)
            left, right, child = struct.unpack_from("<III", directory, off + 68)
            name = directory[off:off + max(name_len - 2, 0)].decode("utf-16-le", errors="replace")
            start, size = struct.unpack_from("<II", directory, off + 116)
            raw_entries.append((name, kind, left, right, child, start, size))
        # The root storage is the first entry, of type 5 (some converters name it otherwise than "Root Entry":
        # Narodne novine Županije Posavske 2008, "Y:\\Dokument", MH-159). Only the root's own children are
        # streams of the document: an embedded object (ObjectPool) has its own "WordDocument" or "1Table", which
        # must not replace the document's (MH-159). The children are the red-black tree under the root's child.
        root = raw_entries[0]
        self.entries = {"Root Entry": (root[1], root[5], root[6])}
        todo, seen = [root[4]], set()
        while todo:
            i = todo.pop()
            if i in (FREE, END) or i >= len(raw_entries) or i in seen:
                continue
            seen.add(i)
            name, kind, left, right, _, start, size = raw_entries[i]
            if kind:
                self.entries.setdefault(name, (kind, start, size))
            todo += [left, right]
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


SPRM_OPERAND = {0: 1, 1: 1, 2: 2, 3: 4, 4: 2, 5: 2, 7: 3}
SPRM_PILFO, SPRM_PILVL = 0x460B, 0x260A


def sprms(grpprl: bytes):
    """Yield (sprm, operand) from a grpprl ([MS-DOC] 2.6.1, Sprm.spra gives the operand size)."""
    i = 0
    while i + 2 <= len(grpprl):
        sprm, = struct.unpack_from("<H", grpprl, i)
        i += 2
        spra = sprm >> 13
        if spra == 6:
            if sprm == 0xD608:  # sprmTDefTable: two-byte size
                size = struct.unpack_from("<H", grpprl, i)[0] - 1
                i += 2
            elif sprm == 0xC615 and grpprl[i] == 255:  # sprmPChgTabs with its long form: skip the rest
                return
            else:
                size = grpprl[i]
                i += 1
        else:
            size = SPRM_OPERAND[spra]
        yield sprm, grpprl[i:i + size]
        i += size


def list_props(grpprl: bytes) -> tuple[int | None, int | None]:
    ilfo = ilvl = None
    for sprm, op in sprms(grpprl):
        if sprm == SPRM_PILFO and len(op) == 2:
            ilfo, = struct.unpack("<h", op)
        elif sprm == SPRM_PILVL and op:
            ilvl = op[0]
    return ilfo, ilvl


def roman(n: int) -> str:
    out = ""
    for value, digits in ((1000, "m"), (900, "cm"), (500, "d"), (400, "cd"), (100, "c"), (90, "xc"), (50, "l"),
                          (40, "xl"), (10, "x"), (9, "ix"), (5, "v"), (4, "iv"), (1, "i")):
        while n >= value:
            out, n = out + digits, n - value
    return out


def letter(n: int) -> str:
    """Word's lower-case letter numbering: a … z, then the letter repeated (aa, bb, …)."""
    return chr(ord("a") + (n - 1) % 26) * ((n - 1) // 26 + 1) if n > 0 else ""


def number_text(nfc: int, n: int) -> str:
    if nfc == 0 or nfc == 22:
        return str(n) if nfc == 0 else f"{n:02d}"
    if nfc in (1, 2):
        return roman(n).upper() if nfc == 1 else roman(n)
    if nfc in (3, 4):
        return letter(n).upper() if nfc == 3 else letter(n)
    return str(n)


def lists(word: bytes, table: bytes) -> tuple[dict, dict]:
    """The document's lists: {lsid: [level, …]} and its list format overrides {ilfo: (lsid, {ilvl: start})}."""
    fc_lst, lcb_lst = struct.unpack_from("<II", word, 0x02E2)
    fc_lfo, lcb_lfo = struct.unpack_from("<II", word, 0x02EA)
    out: dict = {}
    if lcb_lst:
        count, = struct.unpack_from("<H", table, fc_lst)
        heads = []
        for k in range(count):
            off = fc_lst + 2 + 28 * k
            lsid, = struct.unpack_from("<i", table, off)
            simple = table[off + 26] & 1
            heads.append((lsid, 1 if simple else 9))
        i = fc_lst + 2 + 28 * count
        for lsid, nlevels in heads:
            levels = []
            for _ in range(nlevels):
                start, = struct.unpack_from("<i", table, i)
                nfc = table[i + 4]
                restart_flags = table[i + 5]
                cb_chpx, cb_papx = table[i + 24], table[i + 25]
                restart_lim = table[i + 26]
                i += 28 + cb_papx + cb_chpx
                cch, = struct.unpack_from("<H", table, i)
                xst = table[i + 2:i + 2 + 2 * cch].decode("utf-16-le", errors="replace")
                i += 2 + 2 * cch
                levels.append({"start": start, "nfc": nfc, "xst": xst,
                               "no_restart": bool(restart_flags & 0x08), "restart_lim": restart_lim})
            out[lsid] = levels
    overrides: dict = {}
    if lcb_lfo:
        count, = struct.unpack_from("<i", table, fc_lfo)
        heads = []
        for k in range(count):
            off = fc_lfo + 4 + 16 * k
            lsid, = struct.unpack_from("<i", table, off)
            heads.append((lsid, table[off + 12]))
        i = fc_lfo + 4 + 16 * count
        for k, (lsid, clfolvl) in enumerate(heads, 1):
            i += 4  # LFOData.cp
            starts = {}
            for _ in range(clfolvl):
                start, flags = struct.unpack_from("<iI", table, i)
                i += 8
                ilvl, start_at, formatting = flags & 0x0F, flags & 0x10, flags & 0x20
                if start_at:
                    starts[ilvl] = start
                if formatting:  # an LVL follows; skip it
                    cb_chpx, cb_papx = table[i + 24], table[i + 25]
                    i += 28 + cb_papx + cb_chpx
                    cch, = struct.unpack_from("<H", table, i)
                    i += 2 + 2 * cch
            overrides[k] = (lsid, starts)
    return out, overrides


def papx_runs(word: bytes, table: bytes) -> list[tuple[int, int, bytes]]:
    """(fc start, fc end, PapxInFkp grpprl with its istd) for every paragraph run of the PAPX FKPs."""
    fc, lcb = struct.unpack_from("<II", word, 0x0102)
    n = (lcb - 4) // 8
    pns = struct.unpack_from(f"<{n}I", table, fc + 4 * (n + 1))
    runs = []
    for pn in pns:
        page = word[(pn & 0x3FFFFF) * 512:(pn & 0x3FFFFF) * 512 + 512]
        crun = page[511]
        rgfc = struct.unpack_from(f"<{crun + 1}I", page, 0)
        for k in range(crun):
            b = page[4 * (crun + 1) + 13 * k]
            data = b""
            if b:
                off = 2 * b
                cb = page[off]
                data = page[off + 2:off + 2 + 2 * page[off + 1]] if cb == 0 else page[off + 1:off + 2 * cb]
            runs.append((rgfc[k], rgfc[k + 1], data))
    return runs


def doc_paragraphs(raw: bytes, pairs: bool = False) -> list:
    """The document's paragraphs, each list paragraph with the label Word numbers it with ("1.", "a)", "-").

    Word stores automatic list labels outside the text: a paragraph's PAPX names its list (sprmPIlfo) and level
    (sprmPIlvl), the list's level gives the number format and the label text ([MS-DOC] 2.9.150 LVL). Counters run
    per list and level; a level's counter restarts after a higher level. Bullets (nfc 23) are written "-".
    Field instructions are dropped as in `doc_text`. With `pairs`, each paragraph is (label, text) instead.
    """
    ole = Ole(raw)
    word = ole.stream("WordDocument")
    flags, = struct.unpack_from("<H", word, 0x0A)
    table = ole.stream("1Table" if flags & 0x0200 else "0Table")
    fc_clx, lcb_clx = struct.unpack_from("<II", word, 0x01A2)
    clx = table[fc_clx:fc_clx + lcb_clx]
    i = 0
    while i < len(clx) and clx[i] == 0x01:
        i += 3 + struct.unpack_from("<H", clx, i + 1)[0]
    lcb, = struct.unpack_from("<I", clx, i + 1)
    plc = clx[i + 5:i + 5 + lcb]
    n = (lcb - 4) // 12
    cps = struct.unpack_from(f"<{n + 1}I", plc, 0)
    chars: list[tuple[str, int]] = []
    for k in range(n):
        fc, = struct.unpack_from("<I", plc, 4 * (n + 1) + 8 * k + 2)
        count = cps[k + 1] - cps[k]
        if fc & 0x40000000:
            off = (fc & ~0x40000000) // 2
            chars.extend((CP1252[word[off + j]], off + j) for j in range(count))
        else:
            text = word[fc:fc + 2 * count].decode("utf-16-le", errors="replace")
            chars.extend((ch, fc + 2 * j) for j, ch in enumerate(text))
    runs = papx_runs(word, table)
    starts = [r[0] for r in runs]
    levels, overrides = lists(word, table)
    counters: dict = {}
    out, current = [], []
    import bisect
    for ch, fc in chars:
        if ch not in "\r\x07":
            current.append(ch)
            continue
        text = clean("".join(current)).replace("\n", " ")
        current = []
        k = bisect.bisect_right(starts, fc) - 1
        label = ""
        if 0 <= k < len(runs) and runs[k][0] <= fc < runs[k][1] and len(runs[k][2]) >= 2:
            ilfo, ilvl = list_props(runs[k][2][2:])
            if ilfo and ilfo > 0 and ilfo in overrides:
                lsid, restarts = overrides[ilfo]
                lvls = levels.get(lsid)
                ilvl = ilvl or 0
                if lvls and ilvl < len(lvls):
                    state = counters.setdefault(lsid, {})
                    level = lvls[ilvl]
                    state[ilvl] = state.get(ilvl, restarts.get(ilvl, level["start"]) - 1) + 1
                    for deeper in [d for d in state if d > ilvl]:
                        del state[deeper]
                    parts = []
                    for c in level["xst"]:
                        if ord(c) < 9:
                            lv = lvls[ord(c)] if ord(c) < len(lvls) else level
                            parts.append(number_text(lv["nfc"], state.get(ord(c), lv["start"])))
                        else:
                            parts.append(c)
                    label = "-" if level["nfc"] == 23 else ("".join(parts) if level["nfc"] != 255 else "")
        if pairs:
            out.append((label if text.strip() else "", text))
        else:
            out.append((label + " " + text.strip()) if label and text.strip() else text)
    if current:
        out.append(("", clean("".join(current))) if pairs else clean("".join(current)))
    return out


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
    if len(sys.argv) not in (2, 3):
        print(__doc__, file=sys.stderr)
        return 2
    with open(sys.argv[-1], "rb") as f:
        raw = f.read()
    print("\n".join(doc_paragraphs(raw)) if "--lists" in sys.argv else doc_text(raw))
    return 0


if __name__ == "__main__":
    sys.exit(main())
