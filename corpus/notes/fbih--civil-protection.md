# Notes on single acts: Federation of BiH, civil protection and fire protection

Part of the notes on single acts of the Federation of BiH (`corpus/notes/fbih.md`); general rules in `corpus/README.md`, conventions
for acts of this kind in `corpus/conventions/civil-protection.md`.

## Zakon o zaštiti od požara i vatrogastvu (MH-1716)

Act: `fbih/zakon-o-zastiti-od-pozara-i-vatrogastvu`

- 64/09 with 77/25 applied (čl. 112 and 114 replaced whole; the two articles are in Croatian and number their paragraphs). Elsewhere paragraphs are
  cited by position, items as `tač. N`.
- The norms are written by hand in `scripts/corpus/fbih_fire_protection_norms.txt`, one line each (cite, modality, addressee, action, conditions, values,
  quote bounds, further references); `fbih_fire_protection_norms.py` cuts the quotes from the articles and writes `norms.jsonl` and `coverage.jsonl`. Change
  the text file, not the JSON.
- Inspection is divided question by question. The civil protection bodies inspect what čl. 145 st. 2 and 3 list (čl. 146 and 147 the Federal Administration,
  čl. 148 the cantonal ones); the ministries of the interior inspect the fire protection measures and plans "osim u pitanjima koja su u čl. 145. i 148.
  ovog zakona, stavljena u nadležnost inspekcije Federalne, odnosno kantonalne uprave civilne zaštite" (čl. 150 st. 1), and čl. 151 divides the objects
  between the Federal Ministry (st. 1) and the cantonal ministries (st. 2). An overlap between two bodies' fire inspection in a cantonal law on the
  organisation of the administration is to be read with these articles (BIH-1886).
- Fines are printed once per paragraph (čl. 166–169) and copied to the norm of each item.
- Slips of the gazette are listed in `meta.json`; those that touch meaning: čl. 149 st. 1 cites "člana 148. stava 1. tačka 2) ovog člana", an item that does
  not exist, and čl. 166 st. 1 tač. 26 cites čl. 149 st. 3 where st. 5 has the duty. Both references are kept as printed.
