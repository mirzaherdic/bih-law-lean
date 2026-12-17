# Leads for the pension candidates session (MH-133), noticed in MH-441

Noticed while extracting the norms of the Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o
socijalnom osiguranju (Službeni glasnik BiH – Međunarodni ugovori 16/03; applied between BiH and Serbia, see its
`meta.json` notes) čl. 16–43. **Not checked as conflicts and no candidate filed**: each needs the reading of scope,
definitions and transitional articles that the candidate stage does (`docs/method.md`), and the treaty's rank against
an entity law is not settled by anything read in `corpus/` (no ratification act or constitutional provision giving
treaties precedence over entity laws was read for this note). Article numbers refer to `articles.jsonl` as it stands.

Two facts frame every lead:

- The treaty entered into force on 1 January 2004 (MH-445; `meta.json`, from the Serbian Ministry of Foreign Affairs and
  the Federalni zavod PIO/MIO; čl. 44 st. 2 dates it from the exchange of ratification instruments, whose day is still in
  no text read). That dates čl. 40 st. 1, 5, 6 and the windows "od 6. marta 1992. godine do dana stupanja na snagu ovog
  sporazuma" of čl. 42 st. 1, 5 and čl. 43 st. 1 (`period_until` '2004-01-01'); whether 1 January 2004 itself is in the
  window ('do dana') is a reading for the candidate.
- The treaty binds "nosilac" / "nadležni nosilac" (čl. 1 st. 1 items 4 and 5): in RS the Fond za penzijsko i
  invalidsko osiguranje Republike Srpske, in FBiH the Federalni zavod za penzijsko/mirovinsko osiguranje (čl. 30).

## RS Zakon o penzijskom i invalidskom osiguranju: provisions that defer to treaties

1. **Minimum pension and pro-rata pensions.** RS čl. 86 excludes the minimum pension of čl. 85 for "srazmjerne
   penzije ostvarene primjenom međunarodnih ugovora o socijalnom osiguranju". Treaty čl. 19 st. 1 is the pro-rata
   computation; čl. 18 is the independent benefit computed on RS service alone, to which RS čl. 86 does not reach (so
   čl. 85 applies). Open point: a pension the Fund granted 1992–2003 counting Serbian service, possibly topped up to the
   minimum, and then re-determined ex officio under treaty čl. 42 st. 1 as a pro-rata pension, loses the top-up under
   RS čl. 86, while RS čl. 172 st. 1 secures rights acquired "po propisima koji su primjenjivani do početka primjene
   ovog zakona". Treaty čl. 40 st. 6 ("neće se ponovo utvrđivati, ako ovim sporazumom nije drugačije određeno") and čl.
   42 st. 1 ("pravosnažnost … neće smatrati preprekom") answer the finality question in the treaty's favour; whether a
   re-determination may lower the amount is not said by either text.
2. **Increased duration.** RS čl. 23 and 30–33 count staž osiguranja "sa uvećanim trajanjem", and RS čl. 43 lowers the
   pensionable age by the increase. Treaty čl. 16 st. 2 counts the other state's increased-duration periods in their
   effective duration only; čl. 40 st. 4 (exception) counts in recognised duration only service before 6 March 1992
   counted so "prema tada važećim propisima". Lead: RS čl. 43 st. 2 defines the increase as the difference between
   increased and effective service "za isti period" without limiting it to RS service; for Serbian service after
   6 March 1992 the treaty allows no increase to be counted. Probably no conflict (the RS law measures its own service),
   but the candidate session should check RS čl. 43 against treaty čl. 16 st. 2 for a person with increased service in
   Serbia.
3. **Special service.** RS čl. 37 st. 1 tač. a counts special service (poseban staž) in double duration for members of
   the SFRY armed forces in armed conflicts from 17 August 1990 to 19 May 1992. Treaty čl. 40 st. 3 lets the
   aggregation of čl. 16 st. 1 and 3 take in only special service established for periods before 1 January 1965 (read
   from "samo"; norm `#cl-40-3.2`). That limit binds aggregation of the other state's service, not the RS Fund's own
   count of RS special service (treaty čl. 18, 19 st. 1 item 1). But see lead 4.
4. **JNA service 1973–1992.** Treaty čl. 41 st. 3 charges insurance periods in active JNA service as a military insured
   person from 1 January 1973 to 6 March 1992 to the state of the person's nationality when the pension right is
   exercised (st. 4: residence for dual nationals; st. 5: the state where an active military person claims). RS čl. 37
   st. 1 tač. a counts double special service for 17 August 1990 – 19 May 1992, which overlaps the treaty window from
   17 August 1990 to 6 March 1992. For a Serbian national who was an active JNA serviceman in that window and claims
   from the RS Fund, the treaty puts the period on Serbia's account, while RS čl. 37 makes the RS Fund count it (doubled).
   Strongest lead of this note; it needs RS čl. 37's scope ("borac, pripadnik oružanih snaga SFRJ") read against "vojni
   osiguranik" and the RS rules on military insured persons, which may not be in `corpus/`.
   Treaty čl. 41 st. 4 cites "lice iz st. 1. i 3."; st. 1 names no person (norm condition "reference as printed").
5. **Treaty čl. 42 st. 2 (conditions under the law applied when the insured event occurred) vs RS čl. 172.** The
   re-determination applies the legislation the competent institution applied at the time of the insured event; RS čl.
   172 st. 4 makes the Fund fix ex officio a new amount for pensions determined from the pension base under čl. 87 of the
   former law (32/00 …), in line with its čl. 77–86, with exceptions (st. 5 tač. a–d). Two ex officio
   re-determinations on different legal bases may meet for the same pension; check whether RS čl. 172 st. 5's exemptions
   (war invalids, NOR participants) are respected by a treaty re-determination.
6. **Procedure and payment (likely no conflict).** RS čl. 116 st. 2 (a claim needing a treaty is complete when the
   foreign institutions' data arrive) fits treaty čl. 34; RS čl. 139 st. 2 (payment abroad under treaties, otherwise by
   reciprocity) fits treaty čl. 35 (national currency, EUR remittance); RS čl. 98 tač. v makes the Fund carry out treaties.
7. **Short periods.** Treaty čl. 17 st. 1 denies a benefit on a total period under 12 months unless the national
   legislation gives one on that period alone; RS čl. 41 needs 15 years for an old-age pension, so the RS Fund never
   grants on a period under 12 months alone and Serbia must count it (čl. 17 st. 2). Treaty čl. 42 st. 5 re-determines
   1992–2003 pensions granted on such periods.

## FBiH Zakon o penzijskom i invalidskom osiguranju (for comparison, not asked)

FBiH čl. 82 st. 1 excludes the minimum pension (čl. 81) for pro-rata pensions "po međunarodnim ugovorima … ukoliko
međunarodnim ugovorom nije drugačije uređeno"; čl. 100 st. 3 sends those with service in BiH to 30 April 1992 to the
FBiH insurer "po zakonu i primjenom međunarodnih ugovora"; čl. 114 st. 2–3 pays pensions abroad under treaties. The
FBiH law's cut-off is 30 April 1992, the treaty's 6 March 1992: a period between the two dates is pre-cut-off under the
treaty and post-cut-off under FBiH čl. 82 st. 2–3 and 100 st. 3–5. FBiH/RS differences are divergences, not conflicts.
