"""MH-732: Cyrillic text read as Serbian Latin, for tools whose patterns are Latin (scripts/bulk/triage.py,
scripts/discovery/run.py).

`read(text)` transliterates by sound, one letter to one letter or digraph (љ lj, њ nj, џ dž), and leaves Latin text as
it is. Gazettes mix look-alike letters of the two alphabets inside words ('лицa' with a Latin a, 'upravlјanja' with a
Cyrillic ј; corpus/notes/canton-tuzlanski.md), so the script is decided word by word: a slipped letter is read as the
letter it looks like in the word's own script ('стoпe' is stope, 'ВiН' is BiH). Offsets change with the digraphs; the
result is for matching only. A quote is always checked against the text as published, never against its reading.

Other readers keep their own rules: scripts/lint/refs.py needs one character for one."""
import re

SOUND = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                 ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p", "r",
                  "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š",
                  "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P", "R",
                  "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž", "Š"]))
SHAPE = dict(zip("аеорсухјкмтАВЕКМНОРСТХЈіІ", "aeopcyxjkmtABEKMHOPCTXJiI"))  # Cyrillic letter -> its Latin look-alike
TO_CYRILLIC = {lat: cyr for cyr, lat in SHAPE.items() if cyr not in "іІ"}    # no і in the Serbian alphabet
CYRILLIC = re.compile("[\u0400-\u04ff]")
WORD = re.compile(r"[^\W\d_]*[\u0400-\u04ff][^\W\d_]*")
_SOUND, _SHAPE, _TO_CYRILLIC = str.maketrans(SOUND), str.maketrans(SHAPE), str.maketrans(TO_CYRILLIC)
_PLAIN_CYRILLIC = re.compile("[" + "".join(c for c in SOUND if c not in SHAPE) + "]")  # no Latin letter looks like it


def is_cyrillic(text: str) -> bool:
    return CYRILLIC.search(text) is not None


def _word(w: str, latin_text: bool) -> str:
    cyr = [c for c in w if CYRILLIC.match(c)]
    lat = [c for c in w if not CYRILLIC.match(c)]
    only_cyr = any(c not in SHAPE for c in cyr)
    only_lat = any(c not in TO_CYRILLIC for c in lat)
    if not lat:
        by_shape = latin_text and not only_cyr   # 'тачка с)' typed in a Latin text
    elif only_cyr != only_lat:
        by_shape = only_lat
    else:
        by_shape = len(lat) > len(cyr)
    return w.translate(_SHAPE).translate(_SOUND) if by_shape else w.translate(_TO_CYRILLIC).translate(_SOUND)


def read(text: str) -> str:
    """The text in Latin letters (unchanged when it holds no Cyrillic letter)."""
    if not CYRILLIC.search(text):
        return text
    # a text with Latin letters and no letter that is only Cyrillic is Latin with slipped look-alikes
    latin_text = not _PLAIN_CYRILLIC.search(text) and any(c.isalpha() and not CYRILLIC.match(c) for c in text)
    return WORD.sub(lambda m: _word(m.group(0), latin_text), text)


def read_all(obj):
    """A JSON value with every string (not the keys) read."""
    if isinstance(obj, str):
        return read(obj)
    if isinstance(obj, list):
        return [read_all(x) for x in obj]
    if isinstance(obj, dict):
        return {k: read_all(v) for k, v in obj.items()}
    return obj
