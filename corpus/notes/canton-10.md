# Notes on single acts: Kanton 10 / Hercegbosanska županija

Notes on single acts (or a few acts) of this legal order. The general rules are in `corpus/README.md`; the conventions
for kinds of act in `corpus/conventions/` (education laws: `corpus/conventions/education.md`, MH-229). Each section
names its acts' directories under `corpus/`.

## Education laws (MH-229)

Acts: `canton-10/zakon-o-osnovnom-skolstvu`, `canton-10/zakon-o-srednjem-skolstvu`, `canton-10/zakon-o-visokom-obrazovanju`

- The Kanton 10 school laws (MH-229; Zakon o osnovnom školstvu and Zakon o srednjem školstvu, 12/04 with 12/08 applied)
  were first enacted by the High Representative (Odluke 292/04 and 293/04, Narodne novine HBŽ 7/04) 'na privremenom
  temelju, sve dok ga Skupština Kantona 10 ne usvoji u istom obliku'; the Assembly adopted them on 30. 11. 2004 with
  changes (12/04). The corpus text is the 12/04 text, built from 7/04 with every difference read on the 12/04 scan
  (`scripts/corpus/hbz_education.py`, `scripts/corpus/hbz_readings/`); 7/04 is not an act of its own here. Both laws
  number no paragraph and cite them by position. The secondary law's 12/08 deleted čl. 15 and renumbered čl. 16–119 as
  15–118 without changing the numbers its text cites (čl. 46 cites 'članka 46. stavka 3.', čl. 114 'članku 61.' and
  'članku 64.' in the 12/04 sense: read with the provision they seem to mean, as the norms' conditions say). The higher
  education law 9/09 comes from the gazette's own file, a text layer with no page image: its conversion slips are kept,
  and the heading 'Članak 8.', missing from the layer, is restored. Its text follows the same template as the ŽZH Zakon o
  visokom obrazovanju 10/09 (`canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju`), with different article numbers
  (our čl. N+3 is often ŽZH čl. N) and wording in many places.

## Internal affairs laws (MH-233)

Acts: `canton-10/zakon-o-unutarnjim-poslovima-kantona-10`, `canton-10/zakon-o-policijskim-sluzbenicima-kantona-10`

- The Kanton 10 internal affairs laws (MH-233; Zakon o unutarnjim poslovima Kantona 10 and Zakon o policijskim
  službenicima Kantona 10, both 11/23, as published) print the slips of the OCR-like source they were typeset from ('Bili'
  for 'BiH', 'I Icrcegovini', 'stavka (I)', 'ureduju', 'jrolicijski', 'Hercegbosanske upanije'); `articles.jsonl` keeps
  them, quotes copy them, and norms give the intended word in `action` or `conditions` where it matters. Paragraph
  numbers misprinted '(l)', '1)' or '(1 )' (police law čl. 43, 59, 80, 88, 109, 111, 115, 116: the first paragraph) and
  '(.2)', '(3 ', '(5 )' (interior law čl. 22; police law čl. 69, 80) are not read as numbers: those paragraphs are `¶` units,
  cited on the article. The police law's čl. 133 prints its paragraphs '1)' to '6)' and is one entry. Internal references
  that do not resolve as printed (interior law čl. 11 st. (1) 'članka 23. stavak (1)', čl. 25 st. (4)–(5) 'stavka (3)
  točka 1)' for tač. l, čl. 85 tač. c 'članak 53.' for čl. 54; police law čl. 58 st. (2) 'točke 1)', čl. 89 st. (1)
  'stavaka (3), (4) i (5) ovog članka', čl. 133 item 4 'članka 58. stavak (I) točka b)') are encoded as printed with the
  reading in the norm's conditions. The police officials law sets its article titles without parentheses (in `heading`).
