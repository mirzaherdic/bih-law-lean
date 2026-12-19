# Method: ingesting acts and extracting norms

Part of the method (`docs/method.md`). Read for every ingest and every norm-extraction issue. The rules for the texts
themselves are in `corpus/README.md` (layout, text rules, "Coverage by paragraph and list item", "Validity dates");
sources per legal order in `corpus/SOURCES.md`; the linter run after ingesting in `mechanical-errors.md`.

## Procedure: sources and ingest

Fetch from official sites only (gazettes, parliaments, governments). Write reusable fetchers in `scripts/corpus/`
(Python 3 standard library, or `pip install --user` a small dependency and list it in
`scripts/corpus/requirements.txt`). Put text in `corpus/` as `corpus/README.md` says and update `corpus/INDEX.md`. If a
site blocks automated access or needs an account, record that in `corpus/SOURCES.md` and use another official source;
never use paid databases. Then run the linter on the acts (`python3 scripts/lint/run.py --issue <ISSUE-ID>
<jurisdiction>/<act-slug> …`), read each new entry against `articles.jsonl`, and commit the new entries with their
generated Lean files (`mechanical-errors.md`).

## Procedure: extract norms

Read every article; write `norms.jsonl`. Quotes are verbatim. Link every paragraph and list item to a norm or a review
record and run `python3 scripts/corpus/coverage.py --summary <act dirs>` (`corpus/README.md`, "Coverage by paragraph
and list item"); say in the PR what is left unread and why.
