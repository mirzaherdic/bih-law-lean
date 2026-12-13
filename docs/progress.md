# Progress

One line per finished issue, newest first: date, issue, what changed.

- 2026-12-13 · MH-53 · Ingest administrative procedure: Zakon o upravnom postupku of the state (parlament.ba consolidated text, 306 articles), FBiH (Općina Centar consolidated text checked against 48/99 and 61/22, 306) and Brčko District (Assembly's consolidated version, 294); splitter records division paths and numbered section titles, cuts parlament.ba amendment tails, reads quoted Brčko headings, body-size footnotes and legacy Word .doc (`doc_text.py`). RS law needs hand consolidation (filed MH-57); bylaws filed as MH-58; no norms or findings yet.
- 2026-12-13 · MH-54 · Tooling: `fetch_act.py` reads text-layer PDFs via new `scripts/corpus/pdf_text.py` (vendored pypdf 7.3.1 wheel, own layout honouring /ActualText; drops running headers, footers, page numbers, footnotes; undoes line-end hyphenation); checked on the BiH and RS constitutions, a parlament.ba consolidated law and a Kanton Sarajevo PDF; offline PDF fixture tests. Scanned PDFs (OCR) still out of scope. Unblocks MH-55; filed MH-56 (extract norms, administrative procedure).
- 2026-12-13 · MH-52 · Sources: `corpus/SOURCES.md` covers state, FBiH, RS, Brčko and the ten cantons; `scripts/corpus/fetch_act.py` (HTML, DOCX) ingested Zakon o slobodi pristupa informacijama na nivou institucija BiH (Sl. glasnik BiH 61/23, 53 articles); PDF extraction filed as MH-54, Constitutions as MH-55 (blocked by MH-54).
- 2026-12-13 · MH-51 · Bootstrap: `lake build` (Lean v4.15.0) passes on the runner and in CI with no source change; demo proves (`demo_conflict` uses no axioms); `lake-manifest.json` committed.
- 2026-12-13 · setup · Repository created: Lean core, demo, runner contract, skills, roadmap.
