# MH-207: Hercegovačko-neretvanski kanton, internal affairs — candidate search

Act: `corpus/canton-hercegovacko-neretvanski/zakon-o-unutrasnjim-poslovima-hercegovacko-neretvanskog-kantona` (ZUP: the
Ministry of Internal Affairs' unofficial consolidated text to 6/08 with the amending laws 5/22 and 12/25 applied, 98
entries with the 'Etički kodeks' annex as `Dodatak`; ingested and extracted in MH-206, 345 norms, full coverage). The
canton's Zakon o policijskim službenicima (9/07 … 12/25) is not in `corpus/` (MH-784 ingests it, MH-785 extracts it), so
this search covers the interior law alone; the police officials law, its pair with the interior law and the state laws
on aliens and the border are MH-791 (blocked by MH-785).

The HNK interior law is older than the 2014–2018 interior laws of the USK, ZDK and BPK (its base is of 1998, with the
2002 commissioner chapter, čl. 19a–19i), but it shares their commissioner and Independent Board model, so those laws'
findings were read as controls (USK MH-152/153, ZDK MH-180, BPK MH-189, SBK MH-198).

Federal law read where it binds the canton (all in `corpus/fbih/`): FBiH Zakon o unutrašnjim poslovima 81/14 čl. 1, 3,
4, 6, 14, 25, 26, 37, 38, 65–69, 96, 102, 103 (BIH-0400, BIH-0404–0406, BIH-0416); FBiH Zakon o upravnom postupku čl.
27–35 (conflicts of competence); FBiH Zakon o organizaciji organa uprave čl. 1, 2, 51, 52, 63, 83–86, 89; FBiH Zakon o
penzijskom i invalidskom osiguranju čl. 2, 33–35, 39–41, 48; FBiH Zakon o radu čl. 1, 20a and the Uredba o postupku
prijema u radni odnos u javnom sektoru čl. 1, 5 (BIH-0050); FBiH Zakon o ministarskim, vladinim i drugim imenovanjima
čl. 1–3, 12 (BIH-0401, BIH-0403); Ustav FBiH čl. IV.C.10 st. 1–2, V.1, IX.7, IX.11a (BIH-0390); Ustav BiH čl. III st. 1.

## What was read

Every entry in order: scope and the aliases first (čl. 1, 2, the 'u daljnjem tekstu' names, čl. 24 st. 1 'policajac',
26 st. 1–3 'ovlaštena službena lica', 40 st. 2 'smrtonosna sila', 19c st. 4 'rukovodna pozicija u policiji'), the
transitional and final articles (čl. 78–80, 79b repealed by 5/22), then each chapter: competences and organisation (čl.
2–16), the minister, the commissioner, the deputy, the head of the uniformed police and the acting commissioner (čl.
17–19k, as 5/22 and 12/25 left them), the Independent Board (čl. 19d–19h), the police (čl. 22–25), the powers and duties
of authorised officials (čl. 26–44: detention, means of force, firearms, legal aid), relations with the Federal Ministry,
other cantons and municipalities (čl. 45–54), employment, discipline and suspension (čl. 55–70), training (čl. 71–77)
and the annex. The act was compared within itself and with the federal provisions above.

## Tool searches

- `scripts/corpus/definitions.py` on the act: 0 definitions found by the tool (3 aliases), no circle, no pair. Read by
  hand: the four definitions above, one each per term; 19c st. 4 defines 'rukovodna pozicija u policiji' (used in the
  same paragraph as 'rukovodnim pozicijama') as 'poziciju inspektora ili višu'; 'inspektor' is a rank of the police
  officials law, not in `corpus/` (MH-791 reads it against those ranks). No unsatisfiable or indeterminate definition.
- No discovery schedule: no group of provisions sorts cases by one measure (see the record's `threshold_grid` note), and
  the category-shaped provisions are each ordered by a priority rule (below).

## Candidates added (1)

| Id | Provisions | Kind | Note |
|---|---|---|---|
| BIH-0780 | ZUP čl. 8 vs FBiH Zakon o unutrašnjim poslovima čl. 6 st. 1–2 | duty_conflict (cross_jurisdiction) | the federal minister's urgent interim decision in a conflict of competence applies 'do odluke Vlade Federacije' (HNK) vs until the Constitutional Court's decision (FBiH; Ustav FBiH čl. IV.C.10 st. 1 tač. b); no provision read gives the Government of the Federation that decision (FBiH Zakon o upravnom postupku čl. 28 tač. 4 gives administrative conflicts between federal and cantonal bodies to the Supreme Court). Rests on the consolidation's text of čl. 8 |

## Pairs read and dropped

- **ZUP čl. 17 st. 3 tač. 10 (12/25) vs čl. 19b st. 3 tač. 3–4 (tač. 4 by 5/22), 11 st. 4, 62 st. 1, 69 st. 2.** 12/25
  deleted from item 10 the exception 'izuzimajući one službenike i namještenike koji odgovaraju policijskom komesaru', so
  the minister 'odlučuje o pravima i dužnostima službenika i namještenika Ministarstva', police staff included, while the
  commissioner decides on employment, termination, deployment and transfer in the Police Administration, appoints the
  heads of police administrations, interrupts his officers' leave and suspends them. One act: posterior does not order
  provisions of one consolidated act (`formalizing.md`), and each commissioner rule is strictly narrower than item 10
  (the decisions it names, for the Police Administration's staff), so specialis settles every pair for the commissioner.
  The deletion leaves the minister the rights and duties of police staff that no special rule gives the commissioner
  (pay, leave other than its interruption; awards are the minister's by čl. 66 st. 2). Not recorded.
- **ZUP čl. 61 st. 1 tač. 2–6, st. 2–3 vs čl. 19f st. 2 (eighth indent, b) and 19gg st. 1–2.** 12/25 made the cases of
  čl. 61 tač. 2–6 grounds on which the Independent Board proposes the commissioner's dismissal (19f), the Government may
  refuse the proposal and the procedure then ends (19gg st. 2), while čl. 61 ends any authorised official's employment
  in those cases by decision, and 61 st. 3 (12/25) exempts the commissioner and deputy only from tač. 1. Read a contrario
  61 st. 3 keeps tač. 2–6 for the commissioner; but 19f/19gg govern exactly the commissioner in those cases, a strict
  subset of čl. 61's situations, so specialis settles for 19f/19gg (one act, one amending law for both changes). Not
  recorded.
- **ZUP čl. 19gg st. 2 vs st. 3.** The Government may disagree with a dismissal proposal (the procedure ends) and must
  relieve the commissioner in the cases of st. 3 (a final prison sentence of six months or more, final disciplinary
  termination, …). Ending the proposal procedure forbids no dismissal under st. 3; both can be honoured. 'u slučaju
  gubitka radne sposobnosti (invalid I. kategorije)' matches the federal law's first category (FBiH ZPIO čl. 39 tač. b,
  48 st. 3): it can hold.
- **ZUP čl. 40 st. 4 vs st. 1–2.** A firearm 'izuzetno' to stop a suspect who is expected to attack a protected person
  or object, against deadly force (firing at a person, st. 2) 'samo … za zaštitu života' (st. 1). St. 1 itself orders
  every measure to be 'dosljedna ovom prioritetu' (the protection of life): an express ordering within the article, read
  as limiting st. 4 (to protected persons, or to a use of the firearm that is not deadly force). Settled by that clause
  (compare BIH-0761/0743/0712, where no such ordering clause stands in the article). Not recorded.
- **ZUP čl. 41 st. 3 vs čl. 40 st. 3 tač. 2.** An officer in a unit fires only on the commander's order, against
  self-defence: čl. 41 st. 3 is strictly narrower (officers in a unit), specialis settles; criminal-law self-defence is
  outside the act.
- **ZUP čl. 19j st. 2 vs 19k st. 1–2 (12/25 deleted 'isteka mandata').** Where the terms of the commissioner and the
  deputy end on the same day, 19k no longer names the expiry, but it keeps 'ili drugog stvarnog ili pravnog razloga',
  which covers it (the end of a term is a legal reason). No gap; the deletion has no effect on the outcome. Likewise the
  three-month limits of 19k st. 1 and 8 end in a legal reason that brings st. 2 (a new acting commissioner) into play.
- **ZUP čl. 19f st. 2 (fourth indent, 'predlaže ministru kandidata') vs 19g st. 1 (5/22, 'jednog ili više kandidata').**
  'kandidata' may be read as a plural genitive, and 19g, the later and special wording, is how the proposal is made; the
  minister forwards it within seven days. No collision.
- **ZUP čl. 19c st. 5 vs 61 st. 3.** Eligibility at the start of a term against the end of employment: different
  situations, no collision. ZUP čl. 19c st. 4 vs 19k st. 4–5: conditions for different posts.
- **ZUP čl. 8 against FBiH čl. 6 apart from BIH-0780:** for conflicts outside the shared tasks the federal law says
  nothing (as BIH-0404).
- **ZUP čl. 7, 52 vs FBiH čl. 3 st. 3, 66, 96 and Zakon o organizaciji organa uprave čl. 85–86:** čl. 52 (the Federal
  Ministry bears the costs of tasks it entrusts) and čl. 86 (the canton bears the costs of a federal takeover after its
  failure) govern different situations; as BIH-0405. **ZUP čl. 14, 45 st. 2 vs FBiH čl. 38 st. 2:** the same notice duty,
  as BIH-0406.
- **ZUP čl. 16 st. 1 vs Ustav FBiH čl. IX.11a, V.1, IX.7:** proportional representation by the 1991 census until Annex 7
  is implemented, as the Constitution says: no BIH-0390/BIH-0748 conflict.
- **ZUP čl. 19d st. 2, 19e st. 2 vs the appointments law:** as BIH-0401 and BIH-0403 (no collision). The commissioner is
  a 'rukovodeći službenik' of the Ministry (19a st. 1), a civil-service post the appointments law does not cover
  (čl. 2 tač. 1.5 (ii)).
- **ZUP čl. 15 st. 1 vs Zakon o organizaciji organa uprave čl. 52 tač. 2:** the minister adopts the rulebook with the
  Government's consent, as the federal law says.
- **ZUP čl. 63a vs FBiH ZPIO čl. 33–34:** twelve months counted as sixteen months of insurance service; čl. 34 lets a
  cantonal law set posts with increased duration. No conflict.
- **ZUP čl. 61 st. 1 tač. 1 ('40. godina penzijskog staža') vs FBiH ZPIO čl. 40 (40 years of insurance service):** an
  official whose pension service includes special service may leave employment before he has a right to an old-age
  pension; the cantonal rule ends employment, the federal one sets pension conditions, for different addressees. No
  conduct collides (the employment rules for cantonal civil servants are MH-792).
- **ZUP čl. 56 st. 2 vs FBiH Zakon o radu čl. 20a st. 2 and the Uredba (BIH-0050):** čl. 20a st. 2 lists institutes,
  agencies, directorates, administrative organisations, public institutions and companies, not ministries, and the
  Uredba covers only federal employers; a cantonal ministry's staff are under the civil service laws, not in `corpus/`
  (MH-792).
- **ZUP čl. 19d st. 2, 19e st. 1, 19h, 19c st. 2 (EUPM):** each limited to the EUPM's mandate or to reports it issued;
  spent, not dead (the conditions could hold until 2012) and not impossible.
- **ZUP čl. 26 st. 9 (the Government sets how ranks are granted) vs čl. 78 seventh indent (the minister's regulations on
  ranks):** read with the police officials law, which governs ranks, in MH-791.

## Deferred

- Comparison with the HNK Zakon o policijskim službenicima (commissioner, ranks, end of employment, suspension,
  discipline, probation), and čl. 2 tač. 6 and 12 tač. 17 against the state laws on aliens, identity cards, residence and
  the border: MH-791 (blocked by MH-785).
- Employment of the Ministry's staff (čl. 55–61, 67–70) against the FBiH civil service laws: MH-792 (ingest).
- Detention (čl. 31 st. 2, 32–35) against the FBiH Zakon o krivičnom postupku (not in `corpus/`; MH-92 ingests the
  criminal procedure laws): MH-96, the criminal procedure candidate search (comment added there).
