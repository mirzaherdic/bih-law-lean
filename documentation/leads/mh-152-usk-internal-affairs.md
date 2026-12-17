# Leads for "Unsko-sanski kanton: find candidates in internal affairs" (MH-153), noticed in MH-152

Noticed while ingesting and extracting the two internal affairs laws of Unsko-sanski kanton (the Zakon o unutrašnjim
poslovima USK 13/16, 16/17, 8/24, "ZUP" below, and the Zakon o policijskim službenicima USK 27/24 – prečišćeni tekst,
"ZPS"). **Not checked as conflicts**: each needs the reading of scope, definitions and transitional articles that the
candidate stage does (`docs/method.md`). Leads marked ✓ were read against `articles.jsonl` in MH-152. Some are
mechanical defects (references to the wrong paragraph whose target exists), which the linter does not catch.

## Between the two laws (same legal order)
- ✓ Dismissal of the director of the Police Administration: ZUP čl. 51 (the Independent Board proposes dismissal to the
  Government in eight cases a)–h), and čl. 51a the minister when the Board cannot sit) against ZPS čl. 62 (the body that
  appoints the director "razriješit će ga" in five cases a)–e), e.g. any final sentence for a criminal offence, where
  ZUP čl. 51 tač. g) names a prison sentence and tač. f) a confirmed indictment). ZPS čl. 60 leaves the procedure and the
  competent body to the law on the police body (ZUP), so read čl. 60 first.
- ✓ Conditions for the director: ZUP čl. 38 (as amended by 8/24: tač. d) "čin glavnog inspektora ili viši čin") and
  ZPS čl. 59 st. 1 (at least the rank of chief inspector) now agree on the rank; ZUP čl. 38 lists further conditions,
  ZPS čl. 59 st. 2 refers to them.
- ✓ Mandate: ZUP čl. 47 st. 1 and ZPS čl. 61 (four years, renewable once): consistent.

## ZUP (13/16, 16/17, 8/24)
- ✓ 8/24 čl. 15 removed the consent of the Assembly's Komisija za izbor i imenovanja from čl. 72 st. 2 (the minister's
  rulebook on appointing members of the Public Complaints Board), but čl. 96 st. 3 still requires that consent for the
  same rulebook ("uz saglasnost Komisije za izbor i imenovanja Skupštine kantona … (član 72. stav (2))"). An amendment
  lead (scope `amendment`).
- ✓ čl. 45 after 8/24 čl. 9: st. 2 forwards "prijedlog iz stava (1)", but the new st. 1 no longer speaks of a proposal
  (only of repeating the competition); st. 3 (former st. 4) still cites "stava (3)" (itself) and "stava (2)" in the old
  numbering. Mechanical.
- ✓ 'policijski komesar' left in čl. 26 st. 3 (opening words), čl. 36 tač. e), čl. 51 (opening words), article titles and
  the titles of Poglavlje V and VI, because 8/24 čl. 17 lists provisions and not these (meta.json notes). Only a
  terminology defect unless someone reads a second office into it.
- ✓ čl. 81 st. 4: the Federal ministry or another canton bears the costs of activities "navedene u st. (1) i (2)", but help
  to other cantons is st. 3; st. 1–2 are federal tasks only.
- čl. 59 st. 2 reserves the written warning for the breach in čl. 55 tač. h) (reported by the extracting session; check
  whether the letter is right).
- čl. 86 refers to cooperation "iz člana 83." where čl. 85 (cooperation in criminal matters) may be meant.
- čl. 6 st. 3 cites "stava (1) ovog zakona" (read as st. 1 of the article).

## ZPS (27/24 – prečišćeni tekst)
- ✓ čl. 92 (severance for officers declared surplus): st. 1 six monthly salaries for every dismissed officer, st. 2 nine for
  10–15 years of service, st. 3 twelve for "najmanje 15 godina": an officer with exactly 15 years falls under st. 2 and 3,
  and st. 1 does not say it applies only below 10 years. Intra-act lead.
- ✓ čl. 101 st. 5 "Izuzetno od stava (3)" (the schedule is in st. 4); st. 6 cites "stava (6)" (itself; st. 5 meant).
  Mechanical.
- ✓ čl. 95 cites "Odjeljka 4. Poglavlje IX." for the compensation amounts; compensation is Poglavlje VI (Odjeljak D. Ostale
  naknade), Poglavlje IX is disciplinary responsibility. Mechanical.
- ✓ Linter entries LINT-00078 (čl. 132 tač. e cites čl. 129 st. 7, six paragraphs) and LINT-00079 (čl. 133 cites čl. 64
  st. 7, six paragraphs).
- čl. 54 st. 1 calls the list of čl. 53 st. 3 the "konačna lista"; the final list is that of čl. 53b.
- čl. 38b and čl. 114b run deadlines "od dana stupanja na snagu ovog Zakona" and čl. 135 st. 3 speaks of "ovog Zakona o
  izmjenama": wording of amending laws taken over by the consolidation, with no date in the text.
- čl. 133 tač. a) cites "član (6)" with no article number; čl. 124 st. 3 tač. d) names "Službene novine Kantona" (the
  canton's gazette is the Službeni glasnik).
- Against FBiH law (read the FBiH Zakon o policijskim službenicima first, not in `corpus/`): the cantonal law copies the
  federal model, so divergences there are FBiH/canton divergences, not conflicts, unless a federal law binds the canton.
