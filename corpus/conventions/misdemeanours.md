# Norm conventions: misdemeanour law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Misdemeanour law (MH-939, the FBiH Zakon o prekršajima) uses these addressees: `body that lays down misdemeanours (organ ovlašten za
  donošenje propisa o prekršajima)`, `court (sud)` (the municipal court, čl. 3), `second-instance court (drugostepeni sud)` (the cantonal
  court), `authorized body (ovlašteni organ)` (police, inspection or another body with public powers), `court or authorized body (…)`,
  `defendant (okrivljeni)`, `punished person (kažnjenik)`, `injured party (oštećeni)`, `appellant (žalitelj)`, `applicant for
  proceedings`, `party to the proceedings (defendant or authorized body)`, `person punished without justification (neopravdano kažnjena
  osoba)`, `this Law` for definitions, grounds and consequences.
- **Limits on fines are norms for the body that lays them down, not for the offender.** One norm per kind of offender, named in `action`:
  a lowest fine is a `prohibition` with `fine_min_km`, a highest fine a `permission` with `fine_max_km`; the condition says whether a law
  or a decree or decision lays the misdemeanour down. A fine that is only a condition (reprimand, discontinuance, limitation, panel of
  the court) has the same keys (`fine_max_km`, or `fine_over_km` for 'more than') on the court's norm: read `addressee` and `action`
  before comparing amounts.
- Other value keys: `limitation_years`, `ban_min_days`, `ban_min_months`, `ban_max_months`, `ban_max_years`, `detention_days_max`,
  `discount_percent`, `hours_min`, `hours_max`, `hours_per_day_max`, `age_min`, `age_under`, `copies_min`.
- State misdemeanour law (MH-1475, `state/zakon-o-prekrsajima`): the same addressees and value keys. Here `court (sud)` is a court of the
  Federation, Republika Srpska or Brčko District (čl. 3 st. 1 tač. e, čl. 9), not a municipal court alone, and `body that lays down
  misdemeanours` is the BiH legislature or the Council of Ministers (čl. 4). New keys: `limitation_years_max` (the longest limitation period a
  law may set, čl. 22 st. 2; on the legislature's norm, not on a prosecution) and `deadline_working_days_abroad` (delivery by post outside
  BiH, čl. 29 st. 3, next to `deadline_working_days` for delivery in BiH).
- Cantonal public order laws (MH-1646, the Zakon o javnom redu i miru of USK, ZDK and TK). **Each listed conduct is a `prohibition` that carries its fine**: the norm on
  the list (USK čl. 7 st. 1, ZDK and TK čl. 3 st. 1) opens `action` with `(item N)`, has the fine of the penal article in `values` and names that provision in `refs`
  (the quote holds the conduct only). An item with separate kinds of conduct (refusing an order, obstructing an official) has one norm each. The offender's penal article
  has one norm per range, naming its items; articles that fine a legal person and its responsible person for listed items (USK čl. 13, TK čl. 10, ZDK čl. 9) one norm per
  item and kind of offender, the conduct repeated in `action`.
  Addressees: `any person`, `parent, adoptive parent or guardian (…)`, `organizer of the event (priređivač)`, `police directorate (policijska uprava)`, `police officer
  (policijski službenik)`, `shop owner (imalac radnje)`, `person entrusted with running the shop (…)`, `responsible person in the legal person (…)`, `mayor of the
  municipality …`, `court (sud)`. A protective measure 'može se izreći' is a `permission` for the court with the condition 'the text names no actor (passive)'.
  'In a public place' is a condition, `in a public place (na javnom mjestu)`: an item without the words has none.
  Value keys: `fine_min_km`, `fine_max_km`, `fine_km` (a fixed fine), `deadline_days_before` and `deadline_hours_before` (before the event), `start_hour` / `end_hour`
  (ZDK item 26 prints 24), `age_under`, `age_from`, `age_years_max`, `ban_min_months`, `ban_max_months`, `ban_max_years`, `period_years`, `days_after_publication`.
  Citing: TK čl. 2 prints its three terms as paragraphs '1.' to '3.': all on `čl. 2`, `(item N)` in `action`. USK čl. 8 st. 5 letters its items a), b), a), b): on the paragraph.
- Cantonal public order laws that fine the conduct in the list itself (MH-1672, the Zakon o prekršajima protiv javnog reda i mira of Kanton Sarajevo and Bosansko-podrinjski kanton): as MH-1646, but the
  fine stands in the opening words of the paragraph that lists the conduct, so one norm carries both, its quote is the item's words, and there is no norm on a range alone. Legal persons (KS čl. 9, BPK čl. 8):
  one norm per item and kind of offender. KS cites items as `tač.`; the Cyrillic items of BPK have no such form: on the paragraph, `(item a)` to `(item k)` for а, б, ц, д, е, ф, г, х, и, ј, к.
  BPK čl. 9 prints its first paragraph '1.' among '(2)' to '(5)': `čl. 9`. New value: `deadline_hours` with `deadline_from`.
- Public order laws of Županija Posavska and Županija Zapadnohercegovačka (MH-1667): the conventions of MH-1646, with these differences. The list of conducts is itself the penal article, so each item norm has its
  own unit (ŽP `čl. 8 st. 3 tač. a`, ŽZH `čl. 10 tač. h`), carries the fine of the list's opening words and needs no norm per range; the quote holds the conduct only. ŽP items `lj)` have no `tač.` form: on
  the paragraph, `(item lj)` in `action`. ŽZH čl. 9 to 13 number no paragraph, though the law cites them as 'stavka (1)': `refs` name them without `st.`. Articles that fine legal persons (ŽP čl. 9, ŽZH čl. 14 to 18)
  have one norm per item and kind of offender, ŽZH also for `person carrying on an independent business activity (osoba koja obavlja samostalnu poslovnu djelatnost)`. ŽP čl. 8 st. 5 prints its range without a currency
  ('od 300,00 do 900,00'); it is read as KM, as in the other paragraphs.
- Public order laws of Srednjobosanski kanton, Kanton 10 and Hercegovačko-neretvanski kanton (MH-1678): the conventions of MH-1646 and MH-1667, with these differences. SBK čl. 8 mixes items `ć)`, `č)`, `dž)`, `lj)` … with plain
  letters, so all are on `čl. 8`, `(item ć)` in `action`; the fine is that of čl. 9, named in `refs`, and čl. 9 has one norm per range. HNK čl. 5 and K10 čl. 4 to 35 are themselves the penal provisions: no norm per range. K10 čl. 2 items
  `aa)` to `ff)` are on `čl. 2 st. 1`; its čl. 35 prints two paragraphs (2), the second is on `čl. 35`. K10 aggravated forms ('u sastavu grupe', a mask, the reason or the victim) are one norm per paragraph, the alternatives in one
  condition. K10 fines a legal person and a person carrying on an independent business activity in the same sentence: one norm each.
  Misprinted amounts: a reading is in `values` only when the gazette's digits allow one, and `conditions` quotes the print (K10 čl. 11 st. 2, čl. 13 st. 2, the 30 days of čl. 42 st. 2); K10 čl. 6 st. 2 has `fine_max_km` alone. Other
  keys: `period_hours_max` (K10 čl. 39, seizure of sound equipment), `period_days_max` (HNK čl. 8 st. 8, closing of premises), `period_days_min` (K10 čl. 42 and 44, keeping recordings).
