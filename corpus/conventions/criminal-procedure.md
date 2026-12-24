# Norm conventions: criminal procedure law

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index at the end of `corpus/README.md`).

- Criminal procedure (MH-1293, the FBiH Zakon o krivičnom postupku) names the **persons of the proceedings** so, whichever word the article
  uses ('tužilac', 'branilac' of the amending laws included): `court (sud)`, `judge for preliminary proceedings (sudija za prethodni
  postupak)`, `judge for the preliminary hearing (sudija za prethodno saslušanje)`, `single judge (sudija pojedinac)`, `judge (sudija)`,
  `president of the panel (predsjednik vijeća)`, `panel (vijeće)`, `panel of the appellate department (vijeće apelacionog odjeljenja)`,
  `Supreme Court of the Federation (Vrhovni sud Federacije)`, `prosecutor (tužitelj)`, `Chief Federal Prosecutor (glavni federalni
  tužitelj)`, `authorised official (ovlaštena službena osoba)`, `prosecutor or authorised official (…)`, `suspect (osumnjičeni)`,
  `accused (optuženi)`, `suspect or accused (osumnjičeni, odnosno optuženi)`, `counsel (branitelj)`, `injured party`, `party or counsel`,
  `parties`.
- For actions, records and delivery: `person undertaking the action (osoba koja preduzima radnju)`, `record keeper (zapisničar)`,
  `person heard (saslušana osoba)`, `process server (dostavljač)`, `recipient (primatelj)`.
- `body conducting the proceedings (sud, tužitelj ili drugi organ koji učestvuje u postupku)` is the addressee where the article is in the
  passive and more than one body may be bound ('mora se obavijestiti', 'odluke se saopćavaju'). It includes the court and the prosecutor:
  compare its norms with theirs. Where only the court can act, a passive sentence has `court (sud)`.
- Where an article names several judges by stage ('sudija za prethodni postupak, sudija za prethodno saslušanje, sudija, odnosno
  predsjednik vijeća'), the addressee lists them all; each acts in his or her stage (čl. 21 d) and e)), so two such norms do not overlap
  merely because both name the court.
- **Modality.** 'Nije dužan' is a `permission` not to act. 'Protiv rješenja nije dopuštena žalba' is a `prohibition` for `parties` ("appeal
  against …"), a further norm of the paragraph (as in the misdemeanour law). 'Ima pravo i dužan je' (prosecutor, čl. 45) is an `obligation`,
  with "(right and duty)" in the action where the right matters. Which court or judge decides, and which court has jurisdiction, is a
  `competence`. A judge's exclusion is a `prohibition` with one norm per ground.
- English words kept apart: `rješenje` procedural decision, `naredba` order, `presuda` judgment; `odbaciti` reject (inadmissible), `odbiti`
  refuse; `obustaviti` discontinue, `prekinuti` interrupt; `osnovi sumnje` grounds for suspicion, `osnovana sumnja` reasonable suspicion.
- Value keys: `penalty_years_max` / `penalty_years_min` (the penalty prescribed for the offence, a condition on the norm, not a penalty the
  norm imposes), `count` (judges, witnesses), `collateral_degree_max`, `in_law_degree_max`, `experience_years_min`, `hours_per_day`,
  `fine_max_km`, and the `deadline_…` keys with `deadline_from`.
