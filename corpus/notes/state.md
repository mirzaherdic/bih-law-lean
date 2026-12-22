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

## Zakon o osnovama sigurnosti saobraćaja na putevima u BiH (MH-870)

Acts: `state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini`

- **Text.** The Assembly's unofficial consolidation of July 2026 without the words it prints struck through. A copy that shows
  čl. 199, 200, 202 or 221 as law has not left them out.
- **Lists.** Added items '9a)', '78a)' have no `tač.` form: their norms sit on the paragraph and the action starts '(tač. 9a) …'.
  The '1.' items of čl. 184 and 195 have none either.
- **Fines.** One norm per item of the penal articles (čl. 232–239). In force since 35/26 (May 2026): reckless driving (čl. 42a, 234b, 235a).
- **References the amendments left behind** (kept as printed, not reported by the linter where the target exists): čl. 227 to
  čl. 45, 222, 223 and 225; čl. 186 st. 11 to st. (9); čl. 235 st. 3 to tač. 27); čl. 246 st. 1 to čl. 235 tač. 33); čl. 236 tač. 25
  to čl. 172 st. 3 (st. 5 is meant); čl. 252 tač. 18 to the deleted čl. 202. `meta.json` explains each.

## Zakon o ličnoj karti državljana BiH (MH-870)

Acts: `state/zakon-o-licnoj-karti-drzavljana-bosne-i-hercegovine`

- Unnumbered paragraphs cited by position; items '1.' in čl. 5, 6, 13, 36 and 37 have no `tač.` form.
- čl. 19a applied only until 30. 6. 2008 (čl. 41a); each of its norms says so in `conditions`.
- čl. 7 st. 3: the authority that issues the card also decides on the appeal 'as second-instance body'; st. 4 adds an appeal to the
  Ministry of Civil Affairs. čl. 17 st. 1 (over 18: ten years) and st. 3 (over 60: permanent) overlap; st. 3 is the special rule.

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
