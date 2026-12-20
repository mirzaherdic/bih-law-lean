# Leads for a Tuzlanski kanton education candidate search, noticed in MH-697 (adult education)

Noticed while ingesting and extracting the norms of the Zakon o obrazovanju odraslih of Tuzlanski kanton (9/15, 5/22).
**Not checked as conflicts**: each needs the reading of scope, definitions and transitional articles that the candidate
stage does (`docs/method.md`). Some are `mechanical` defects (references left over from 5/22, which replaced or deleted
the provisions they name without changing the references). Article numbers are those of
`corpus/canton-tuzlanski/zakon-o-obrazovanju-odraslih/articles.jsonl` (the current text, 5/22 applied).

## Zakon o obrazovanju odraslih (9/15, 5/22)

- čl. 13 st. 6 (inserted by 5/22: a provider deleted from the Register may apply again for accreditation five years
  after the deletion) against čl. 58 st. 3 (replaced by 5/22: for the offences of čl. 58 st. 1 the provider is given a
  *permanent* ban on delivering adult education programmes and is deleted from the Register). Whether a provider so
  banned may be accredited again after five years is not said.
- čl. 59 st. 1 (transitional, 9/15) names the rulebook of čl. 38 st. 2, an article 5/22 čl. 17 deleted
  (`ref_to_deleted`), and the rulebook of čl. 11 st. 7, which since 5/22 čl. 4 is the rule on the costs of
  accreditation (the rulebook on the procedure is now st. 8): a stale reference (mechanical).
- čl. 13 st. 2–5 still speak of the irregularities found "приликом контроле" (at a check), while st. 1, as replaced by
  5/22, no longer provides a check of the conditions every four years but accreditation every five years; the title is
  now "(Akreditacija)". Which procedure st. 2 refers to is left to reading.
- čl. 28 st. 2 and 3 (5/22, Croatian) cite "članka 15. stavak (2) točke a), b) i d)" and "e), f) i g)" in Latin
  letters; čl. 15 st. 2 prints its items in Cyrillic (а), б), ц), д), е), ф), г)). The letters match by position, but a
  linter reading the scripts apart will not resolve them.
- čl. 58 st. 1 tač. c fines starting new programmes "prije donošenja rješenja o ispunjenosti uvjeta za realizaciju
  novih programa naobrazbe (članak 25.)", but čl. 25 speaks of a decision approving the delivery of a programme
  (rješenje after the commission establishes that the conditions are met, st. 4 and 5): the same decision under
  another name, presumably.
- čl. 7 st. 9 (knowledge acquired by self-directed learning may be proven by examination) against čl. 18 st. 2 as
  replaced by 5/22 (validation by examination at a designated public institution only for informal learning; the 9/15
  text named self-directed learning too). čl. 18 st. 1 still allows proof of knowledge "however acquired".
- čl. 26 st. 1: 5/22 čl. 10 adds "online nastavom" after "дописно-консултативном наставом," without a following comma,
  so the list reads "online nastavom кроз практичан рад" (drafting slip, kept as printed).
