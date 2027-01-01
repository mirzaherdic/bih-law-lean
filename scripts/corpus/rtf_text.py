#!/usr/bin/env python3
"""Prints the paragraphs of an RTF file, one per line (MH-3151: the National Assembly of RS posts some laws of 2006 as RTF).

  python3 scripts/corpus/rtf_text.py FILE.rtf

Reads \\'hh bytes in the code page of the font in use, \\uN characters, list labels (\\listtext) and skips tables of fonts and styles,
headers, footers, pictures and every destination marked \\*. Python 3 standard library only.
"""
import re
import sys
from pathlib import Path

SKIPPED = {"fonttbl", "stylesheet", "colortbl", "info", "pict", "header", "footer", "headerl", "headerr", "headerf", "footerl", "footerr", "footerf",
           "footnote", "object", "listtable", "listoverridetable", "rsidtbl", "generator"}
CODE_PAGES = {0: "cp1252", 238: "cp1250", 204: "cp1251"}
CHARACTERS = {"tab": " ", "line": "\n", "par": "\n", "cell": "\n", "row": "\n", "emdash": "—", "endash": "–", "lquote": "‘", "rquote": "’",
              "ldblquote": "“", "rdblquote": "”", "bullet": "•"}
TOKEN = re.compile(rb"\\([a-z]+)(-?\d+)? ?|\\'([0-9a-fA-F]{2})|\\([^a-z])|([{}])|[\r\n]+|([^\\{}\r\n]+)")


def rtf_paragraphs(raw: bytes) -> list[str]:
    charsets = {int(n): int(c) for n, c in re.findall(rb"\{\\f(\d+)[^{}]*?\\fcharset(\d+)", raw)}
    default = re.search(rb"\\deff(\d+)", raw)
    state = {"skip": False, "font": int(default[1]) if default else 0, "uc": 1}
    stack, out, pending = [], [], 0
    for m in TOKEN.finditer(raw):
        word, number, byte, symbol, brace, text = m.groups()
        if brace == b"{":
            stack.append(dict(state))
        elif brace == b"}":
            state = stack.pop() if stack else state
        elif symbol == b"*" or (word and word.decode() in SKIPPED):
            state["skip"] = True
        elif state["skip"]:
            continue
        elif word == b"f" and number:
            state["font"] = int(number)
        elif word == b"uc":
            state["uc"] = int(number)
        elif word == b"u" and number:
            out.append(chr(int(number) % 65536))
            pending = state["uc"]
        elif word:
            out.append(CHARACTERS.get(word.decode(), ""))
        elif byte:
            if pending:
                pending -= 1
            else:
                out.append(bytes([int(byte, 16)]).decode(CODE_PAGES.get(charsets.get(state["font"], 0), "cp1252"), "replace"))
        elif symbol:
            out.append({b"~": "\u00a0", b"_": "-"}.get(symbol, symbol.decode("latin-1") if symbol in b"\\{}" else ""))
        elif text:
            plain = text.decode("latin-1")
            out.append(plain[pending:])
            pending = max(0, pending - len(plain))
    return "".join(out).split("\n")


if __name__ == "__main__":
    print("\n".join(rtf_paragraphs(Path(sys.argv[1]).read_bytes())))
