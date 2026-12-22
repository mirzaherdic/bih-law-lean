# Notes on single acts: Bosnia and Herzegovina (state)

Notes on single acts (or a few acts) of this legal order, moved here unchanged from `corpus/README.md` by
MH-638. The general rules are in `corpus/README.md`; the conventions for kinds of act in `corpus/conventions/`.
Each section names its acts' directories under `corpus/`.

## Izborni zakon BiH (MH-243)

Acts: `state/izborni-zakon-bosne-i-hercegovine`

The Izborni zakon BiH numbers its articles per chapter and is cited so ("član 1.5 stav (2)"): its ids are `čl. 1.5`, `čl. 1.2b`,
`čl. 9.12a` (suffix letters in Latin lower case), norms ids `#cl-1.5-2`, `#cl-1.1a-t9`; `part` joins the chapter and sub-chapter
titles (`POGLAVLJE 9 - … / Potpoglavlje A - …`), and `scripts/corpus/election_law.py` builds it (MH-243).

## Zakon o ministarstvima i drugim organima uprave BiH (MH-479)

Acts: `state/zakon-o-ministarstvima-i-drugim-organima-uprave-bosne-i-hercegovine`

- The state Zakon o ministarstvima i drugim organima uprave BiH (MH-479, extracted in part: čl. 12, the Ministry for Human
  Rights and Refugees, for BIH-0164) gives each item of a ministry's list of competences ('nadležno je za: - …', dashes,
  no `tač.` form) one `competence` norm on the paragraph (`čl. 12 st. 1`, ids `#cl-12-1`, `#cl-12-1.2` … in the list's
  order), the action 'is competent for (item N) …', the quote the lead-in and the item joined by ' … '; the addressee is
  `ministry (Ministarstvo za ljudska prava i izbjeglice BiH)` as in the Zakon o azilu. Its paragraphs are not numbered
  but cited by position ('u članu 12. stav 1.'), so `st. P` is the P-th paragraph.

## Zakon o graničnoj kontroli, Zakon o Graničnoj policiji, Zakon o prebivalištu i boravištu, Zakon o strancima (MH-878)

Acts: `state/zakon-o-granicnoj-kontroli`, `state/zakon-o-granicnoj-policiji-bosne-i-hercegovine`,
`state/zakon-o-prebivalistu-i-boravistu-drzavljana-bosne-i-hercegovine`, `state/zakon-o-strancima`

- **Which law is in force.** Border control is the law of 2025 (7/25), not 53/09. An act that cites 'Zakon o graničnoj kontroli' with
  53/09, or the 'Zakon o nadzoru i kontroli prelaska državne granice' or the 'Zakon o kretanju i boravku stranaca i azilu', cites a
  replaced law; the Border Police law itself does (čl. 7, 15).
- **Penal items** of the border control law (čl. 80, 81) name the breached provision in brackets: it is in `refs`. Items 'aa)' to 'gg)'
  of čl. 80 st. 2 have no `tač.` form: their norms sit on the paragraph and the action starts '(tač. aa) …'.
- **Border zone.** The Border Police law (čl. 8) and the border control law (čl. 5 tač. h) both set 10 km from the border line.
- **References that do not fit** (kept as printed, explained in each `meta.json`): border control čl. 79 st. 2, 80 st. 2 tač. a, 81
  st. 1 tač. o, 82 st. 4 tač. a; Border Police čl. 9 st. 3, 16 st. 2, 22 st. 3; residence čl. 4 st. 2, 7a st. 2, 8 st. 10.
- **Transitional provisions of amending laws**: Border Police čl. 22a and 23a are 59/09's own; residence čl. 8a counts from 58/15.
- **Lists '1.'** in the Border Police law (čl. 6, 7, 10) and the residence law (čl. 3, 6, 30, 31, 32) have no `tač.` form.
