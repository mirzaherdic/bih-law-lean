#!/usr/bin/env python3
"""Text of gazette pages whose Cyrillic font maps its letters to shifted code points.

  shifted_cyrillic.py FILE.pdf      print the decoded paragraph lines (gazette_lines)

The copy of Službeni glasnik Republike Srpske 67/13 that APIF posted (the RS Zakon o registraciji poslovnih
subjekata, MH-302) draws Cyrillic letters whose text layer reads 'ɇɚ ɨɫɧɨɜɭ ɱɥɚɧɚ' for 'На основу члана': the font's
ToUnicode table puts А…я (U+0410–U+044F) 0x1D6 code points lower (U+023A–U+0279), and the letters outside that
block on their own code points (Ј ȳ, Њ ȵ, ђ ɻ, ј ʁ, љ ʂ, њ ʃ, ћ ʄ; Љ ȴ and Ђ ȭ, read in 'ɍɉɊȺȼȴȺȵȿ' УПРАВЉАЊЕ and 'ɊɍɄɈȼɈȭȿȵȿ' РУКОВОЂЕЊЕ of the RS Zakon o
Agenciji za bankarstvo 59/13, whose gazette page the Ministry of Finance posted in the same font, MH-318; Ћ ȶ in 'ɂɋɉɅȺȶȿɇɂɏ'
ИСПЛАЋЕНИХ of the RS Zakon o obaveznom zdravstvenom osiguranju 93/22, posted by the Health Insurance Fund, MH-341; џ ʇ in 'ɛɭʇɟɬɭ' буџету of the RS law 33/14, MH-3002; Џ ȹ in 'ȻɍȹȿɌȺ' БУЏЕТА of
the scholarship rulebook's amendment 58/25, MH-3168). Latin letters, digits and punctuation are
read correctly. decode() maps them back; any other character of U+0200–U+02FF stops it, so a letter not yet seen
is never guessed.

The capitals read as Latin small letters, so the text is decoded before pdf_text.py's layout steps (running headers,
headings in capitals). Each printed line of that PDF starts in one font ("TimesNewRomanPSMT-Identity-H") and ends in
another ("TimesNewRomanPSMT"), so pdf_text.py's joining, which needs the same font across a line break, would keep every
printed line apart; gazette_lines joins them by the first-line indent instead, as yu_font.py does for the old RS gazette
pages (yu_font.paragraphs).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

SHIFT = 0x1D6
OTHERS = {"ȭ": "Ђ", "ȳ": "Ј", "ȴ": "Љ", "ȵ": "Њ", "ȶ": "Ћ", "ȹ": "Џ", "ɻ": "ђ", "ʁ": "ј", "ʂ": "љ", "ʃ": "њ", "ʄ": "ћ", "ʇ": "џ"}


def decode(text: str) -> str:
    out = []
    for ch in text:
        c = ord(ch)
        if ch in OTHERS:
            out.append(OTHERS[ch])
        elif 0x23A <= c <= 0x279:
            out.append(chr(c + SHIFT))
        elif 0x200 <= c <= 0x2FF:
            raise ValueError(f"shifted_cyrillic: unknown code point U+{c:04X} in {text[:60]!r}")
        else:
            out.append(ch)
    return "".join(out)


def gazette_lines(raw: bytes) -> list[str]:
    """The decoded paragraphs of such a PDF, running headers, footers and page numbers dropped."""
    from fetch_act import ARTICLE  # noqa: PLC0415
    from pdf_text import drop_running, page_lines  # noqa: PLC0415
    import yu_font  # noqa: PLC0415
    pages = page_lines(raw)
    for _, _, lines in pages:
        for line in lines:
            line.text = decode(line.text)
    return [text for text, _ in yu_font.paragraphs(drop_running(pages, ARTICLE), ARTICLE)]


def main() -> int:
    for line in gazette_lines(Path(sys.argv[1]).read_bytes()):
        print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main())
