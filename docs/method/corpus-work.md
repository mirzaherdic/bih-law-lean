# Method: ingesting acts and extracting norms

Part of the method (`docs/method.md`). Read for every ingest and every norm-extraction issue. The rules for the texts
themselves are in `corpus/README.md` (layout, text rules, the `norms.jsonl` conventions, "Coverage by paragraph and
list item", "Validity dates"; read it whole); the norm conventions for each kind of act (the addressees and value keys
of a domain's laws and bylaws) in `corpus/conventions/<domain>.md`; notes on single acts in
`corpus/notes/<jurisdiction>.md` (MH-638; `corpus/conventions-and-notes.md` and, for the notes, `corpus/conventions-and-notes--notes.md` (cantons: `…--notes-cantons.md`), generated, list every block and its file); sources per legal
order in `corpus/SOURCES.md` (licence, sites, URL patterns, access limits, gaps; read it whole) and the records of
the sources of single acts in `corpus/sources/<jurisdiction>.md`, with the blocks of a sweep over several legal orders in
`corpus/sources/several.md` (MH-642; `corpus/sources/README.md` lists every section and its files); the linter run after ingesting in `mechanical-errors.md`.

## Procedure: sources and ingest

An act ingested for a core gap is registered in the same PR: add its folder (`fbih/zakon-o-…`) to the gap's `acts` in
`scripts/backlog/tier1.json`, or its follow-ups are refused (`documentation/tier1-queue.md`).

Fetch from official sites only (gazettes, parliaments, governments). Write reusable fetchers in `scripts/corpus/`
(Python 3 standard library, or `pip install --user` a small dependency and list it in
`scripts/corpus/requirements.txt`). Put text in `corpus/` as `corpus/README.md` says and add the act's row to
`corpus/index/<jurisdiction>.md` (what a sweep left out, and why: `corpus/INDEX.md`). A long file has parts named by subject
(`corpus/sources/fbih--finance.md`); its opening names them, and new text goes to the part of its subject. Give
each act its legal domains (`python3 scripts/corpus/legal_domains.py set …`; `corpus/README.md`, MH-955). If a
site blocks automated access or needs an account, record that in `corpus/SOURCES.md` and use another official source;
never use paid databases. Record where each act's text came from (URLs, file names, quirks of the source) under a heading
naming the issue in `corpus/sources/<jurisdiction>.md` (a sweep's lead that covers several legal orders in
`corpus/sources/several.md`), and regenerate the index, `corpus/sources/README.md` (cantons: `README--cantons.md`; `python3 scripts/integrate.py`; MH-768, MH-953); what
applies to a whole site or gazette goes to that legal order's section of `corpus/SOURCES.md`. Then run the linter on the acts (`python3 scripts/lint/run.py --issue <ISSUE-ID>
<jurisdiction>/<act-slug> …`), read each new entry against `articles.jsonl`, and commit the new entries with their
generated Lean files (`mechanical-errors.md`).

## Procedure: extract norms

Read `corpus/README.md`, the conventions file of the acts' kind and the notes on the acts first. Read every article;
write `norms.jsonl`. Quotes are verbatim. Link every paragraph and list item to a norm or a review
record and run `python3 scripts/corpus/coverage.py --summary <act dirs>` (`corpus/README.md`, "Coverage by paragraph
and list item"); say in the PR what is left unread and why. New norm conventions are a list item of
`corpus/conventions/<domain>.md` that opens with the kind of act and the issue ("- Labour laws (MH-69) …"), notes on an act a
section "## <act> (MH-…)" of `corpus/notes/<jurisdiction>.md`; their index is generated (`python3 scripts/integrate.py`; MH-1039),
the README gets no row.

Read the act page by page with `python3 scripts/show.py articles <act dir>` (each page ends with the command for
the next; `show.py toc <act dir>` shows its size first) rather than with an ad-hoc script whose output is saved to a
file and read again.
