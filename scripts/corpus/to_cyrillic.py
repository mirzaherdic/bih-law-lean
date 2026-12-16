#!/usr/bin/env python3
"""Serbian Latin text written in Cyrillic, for an act recorded from a Latin text whose gazette prints it in Cyrillic
(RS Zakon o stvarnim pravima, MH-412).

  to_cyrillic.py "TEXT"     print the text in Cyrillic

The two alphabets of Serbian map letter for letter, except that the Latin digraphs lj, nj and dž are one Cyrillic
letter each (љ, њ, џ). A digraph is two letters in a few words ('nadživjeti': над-живјети); such words are given in
`exceptions` (Latin word -> Cyrillic word), found by checking the result against a Cyrillic text of the act. Words given
in `keep` (Latin terms the Cyrillic edition also prints in Latin, 'clausula intabulandi') stay as they are; Roman
numerals are handled by the caller, who knows where they stand (a capital 'I' is also the conjunction 'И' in titles in
capitals).

The result is not a reading of a source: the caller must check it against the Cyrillic text it stands for
(rs_property.cyrillic: letter for letter against the gazette pages) and check that latin() of it gives back the text.
"""
import re
import sys

LETTERS = dict(zip("abvgdđežzijklmnoprstćufhcčšABVGDĐEŽZIJKLMNOPRSTĆUFHCČŠ",
                   "абвгдђежзијклмнопрстћуфхцчшАБВГДЂЕЖЗИЈКЛМНОПРСТЋУФХЦЧШ"))
DIGRAPHS = {"lj": "љ", "nj": "њ", "dž": "џ", "Lj": "Љ", "Nj": "Њ", "Dž": "Џ", "LJ": "Љ", "NJ": "Њ", "DŽ": "Џ"}
LATIN_LEFT = re.compile(r"[A-Za-zČĆŽŠĐčćžšđ]")


def word(text: str, exceptions: dict[str, str] | None = None) -> str:
    """One word in Cyrillic. Raises ValueError on a letter Serbian Latin does not have (q, w, x, y)."""
    if exceptions and text in exceptions:
        return exceptions[text]
    out, i = [], 0
    while i < len(text):
        pair = text[i:i + 2]
        if pair in DIGRAPHS:
            out.append(DIGRAPHS[pair])
            i += 2
            continue
        c = text[i]
        if LATIN_LEFT.match(c) and c not in LETTERS:
            raise ValueError(f"no Cyrillic letter for {c!r} in {text!r}")
        out.append(LETTERS.get(c, c))
        i += 1
    return "".join(out)


def to_cyrillic(text: str, exceptions: dict[str, str] | None = None, keep: frozenset[str] = frozenset()) -> str:
    """The text in Cyrillic, word by word; words in `keep` stay Latin, words in `exceptions` take the form given."""
    return re.sub(r"[^\W\d_]+", lambda m: m.group(0) if m.group(0) in keep else word(m.group(0), exceptions), text)


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    print(to_cyrillic(sys.argv[1]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
