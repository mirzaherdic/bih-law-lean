# Corpus

Official texts of BiH legislation, split into articles.

```
corpus/
  SOURCES.md                      where each legal order's texts come from
  INDEX.md                        one row per ingested act: code, title, gazette, version date, status
  <jurisdiction>/<act-slug>/
    meta.json                     title, jurisdiction, rank, gazette refs, source URL(s), fetched_at, consolidated: bool
    articles.jsonl                one {"article": "čl. 12", "part": "DIO …", "section": "1. …", "heading": "(…)", "paragraphs": ["(1) …", "(2) …"]} per line
    norms.jsonl                   extracted norms (docs/method.md stage 2)
    raw/                          downloaded originals (git-ignored)
```

`<jurisdiction>` is `state`, `fbih`, `rs`, `brcko` or `canton-<name>`; `<act-slug>` is the
lower-case ASCII title, e.g. `zakon-o-upravnom-postupku`.

Text stays in its original language and script (Latin or Cyrillic) exactly as published.
Normalise only whitespace and hyphenation. Official texts of laws are not protected by
copyright in BiH, but commercial consolidated editions and their notes can be: take text from
official gazettes and parliament or government sites, not from paid databases.

`articles.jsonl` and `meta.json` are written by `scripts/corpus/fetch_act.py` (see its `--help`;
sources and URL patterns per legal order are in `SOURCES.md`). `article` is always in Latin
(`čl. 12`, `čl. 12a`) so ids stay ASCII-friendly, also for Cyrillic texts; `part` (the enclosing
division titles, outermost first, joined by " / ": `PRVI DIO - OPĆE ODREDBE / I - OSNOVNA NAČELA`),
`section` (a numbered title over one or more articles, as in the administrative procedure laws:
`3. Rok za žalbu`, or `4. … / a) …` with a lettered sub-title) and `heading` (the article's own
title) appear only when the act has them; `paragraphs` keep the act's text, one entry per numbered
paragraph, list items joined by newlines. `meta.json` may carry `notes`: which amendments a
consolidated text includes, what was checked against the official amending acts, and quirks of
the source text kept as published.

`norms.jsonl` lines:

```json
{"id": "fbih/zakon-o-upravnom-postupku#cl-12-1", "article": "čl. 12 st. 1",
 "modality": "obligation|prohibition|permission|definition|competence",
 "addressee": "who must/may act", "action": "what", "conditions": ["when it applies"],
 "values": {"deadline_days": 8}, "refs": ["čl. 40"], "quote": "operative sentence, verbatim"}
```
