import BihLaw.Defeasible

/-!
# BIH-2013: a worker of an authorised organisation without the professional examination: 48 months to pass it (FBiH rulebook 83/21, 78/23 čl. 16) vs must have passed it (FBiH Zakon o zaštiti na radu čl. 66 st. 1)

Formalized in MH-1442. The law (Službene novine Federacije BiH 79/20, published 30. 10. 2020) is in force since 7. 11. 2020 (čl. 93). The rulebook,
issued under its čl. 66 st. 3, was published on 15. 10. 2021 and is in force since the next day (čl. 17). Its čl. 16, as replaced by 78/23
(published 11. 10. 2023), gives 48 months, until 16. 10. 2025.

* Rulebook čl. 16: 'Radnici koji obavljaju stručne poslove iz oblasti zaštite na radu u organizacijama o čijim se zahtjevima bude rješavalo u skladu
  sa Pravilnikom o uvjetima koje moraju ispunjavati ovlaštene organizacije …, bit će u obavezi da stručni ispit polože najkasnije u roku od
  48 mjeseci od dana stupanja na snagu ovog pravilnika.'
* Law čl. 66 st. 1: 'Radnik koji u ovlaštenoj organizaciji obavlja stručne poslove iz člana 64. stav (1) ovog zakona mora imati odgovarajuću stručnu
  spremu i položen stručni ispit koji se odnosi na obavljanje tih poslova, u skladu sa ovim zakonom.'
* Law čl. 88 st. 2: organisations authorised under the law of 1990 that apply in time 'zadržavaju ovlaštenje … sve do donošenja konačnog rješenja po
  podnesenom zahtjevu'.
* Rulebook 23/21 čl. 24 (in force 25. 3. 2021): the same workers must pass 'najkasnije u roku od 24 mjeseca' from the entry into force of the special
  rulebook (83/21), that is by 16. 10. 2023.

**Čl. 16 as a permission.** It speaks to workers who do the tasks and makes the examination due only at the end of the period, so it lets them work until
then; the examination is otherwise a condition for the tasks (rulebook 23/21 čl. 8 st. 3, 9 st. 3, 12 st. 1). Read as a bare time limit it would not
collide (`no_conflict_as_bare_time_limit`), but would then have no use for the workers it names.

**No release.** Čl. 66 st. 3 lets the minister prescribe the content, programme, manner and costs of the examination. Unlike čl. 34 st. 6 for safety
workers it does not let the minister free anybody from it.

**Čl. 88 st. 2 of the law** keeps the authorisation of old organisations and says nothing of their workers' examination. It is still encoded as an
exception, the reading most favourable to the rulebook. The witness is outside it: the organisation already has its new licence.

**The 24 months of rulebook 23/21** do not displace the 48: 83/21 is the later act of the same rank and minister (`later_rulebook_settles`).

**Priority.** A bylaw against its law: not settled. 'U skladu sa ovim zakonom' (čl. 66 st. 1) refers to the law itself and does not yield to the rulebook.
-/

namespace BihLaw.Findings.Bih2013

open BihLaw

/-- A worker assigned to the professional tasks of law čl. 64 st. 1 in an authorised organisation, on a given day. -/
structure Expert where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- the organisation's application is one decided under rulebook 23/21 -/
  applicationUnder2321 : Bool
  /-- the organisation works under its old authorisation, its application still undecided (law čl. 88 st. 2) -/
  oldAuthorisationPending : Bool
  /-- did these tasks when the rulebook entered into force -/
  inPostAtStart : Bool
  /-- has the degree and experience of rulebook 23/21 čl. 8–10 -/
  otherwiseQualified : Bool
  examPassed : Bool
  deriving Repr

structure Conduct where
  /-- carries out the professional tasks (inspections, training, risk assessment) on that day -/
  doesTasks : Bool
  deriving Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o sadržaju, programu, načinu i troškovima polaganja stručnog ispita radnika koji obavljaju stručne poslove iz oblasti zaštite na radu"
    gazette := "Službene novine Federacije BiH 83/21, 78/23", article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article }

/-- Rulebook čl. 16 (quoted above). Conditions encoded: the period runs (16. 10. 2021 to 16. 10. 2025); an organisation whose application is decided under
rulebook 23/21; the worker did the tasks when the rulebook entered into force (the narrower reading of a transitional clause); the degree and
experience are there (čl. 16 postpones only the examination); the examination is not passed. Allowed: carrying out the tasks. -/
def worksOn : Norm Expert Conduct :=
  { source := rulebookSrc "čl. 16"
    enacted := 20211016
    scope := fun w => (20211016 ≤ w.day ∧ w.day ≤ 20251016) ∧ w.applicationUnder2321 = true ∧ w.inPostAtStart = true ∧
      w.otherwiseQualified = true ∧ w.examPassed = false
    deontic := .permission fun _ c => c.doesTasks = true }

/-- Law čl. 88 st. 2 (quoted above), read as widely as possible: it covers the workers too while the application is undecided. -/
def oldOrganisations : Exception Expert :=
  { source := lawSrc "čl. 88 st. 2", holds := fun w => w.oldAuthorisationPending = true }

/-- Law čl. 66 st. 1 (quoted above). Conditions encoded: the law is in force; a worker for the tasks of čl. 64 st. 1 in an authorised organisation (the
situation type). Exception: čl. 88 st. 2. Compliant: whoever carries out the tasks has passed the examination. -/
def examRequired : Norm Expert Conduct :=
  { source := lawSrc "čl. 66 st. 1"
    enacted := 20201107
    scope := fun w => 20201107 ≤ w.day
    exceptions := [oldOrganisations]
    deontic := .duty fun w c => c.doesTasks = true → w.examPassed = true }

theorem law_governs (w : Expert) (h : 20201107 ≤ w.day) (ho : w.oldAuthorisationPending = false) : examRequired.applies w := by
  refine ⟨h, fun e he hh => ?_⟩
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (ho.symm.trans hh)

/-- Wherever čl. 16 lets the worker work on in an organisation outside čl. 88 st. 2, the law forbids it. -/
theorem collide_always (w : Expert) (h : worksOn.scope w) (ho : w.oldAuthorisationPending = false) : Collide worksOn examRequired w := by
  obtain ⟨⟨h1, h2⟩, h3, h4, h5, h6⟩ := h
  exact ⟨Norm.applies_of_no_exceptions rfl ⟨⟨h1, h2⟩, h3, h4, h5, h6⟩, law_governs w (by omega) ho,
    ⟨true⟩, rfl, fun hc => Bool.noConfusion (h6.symm.trans (hc rfl))⟩

/-- 1 March 2024, in an organisation that already has its licence under rulebook 23/21. -/
def witness : Expert :=
  { day := 20240301, applicationUnder2321 := true, oldAuthorisationPending := false, inPostAtStart := true, otherwiseQualified := true,
    examPassed := false }

/-- The witness in words: an engineer has inspected work equipment for an organisation since before October 2021. The organisation applied under
rulebook 23/21 and has its licence. On 1 March 2024 the engineer, who has not passed the examination, carries out an inspection. The rulebook
gives until 16 October 2025 to pass; the law requires a passed examination of whoever does the task. A bylaw against its law is not settled by
any reconciling rule. -/
theorem conflict : GenuineConflict worksOn examRequired :=
  ⟨witness, collide_always witness ⟨⟨by decide, by decide⟩, rfl, rfl, rfl, rfl⟩ rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply; that makes čl. 16 unlawful and does not settle the pair. -/
theorem law_prevails (w : Expert) (h : worksOn.scope w) (ho : w.oldAuthorisationPending = false) : Prevails examRequired worksOn w :=
  (superior_beats_posterior (a := examRequired) (b := worksOn) rfl (by decide) (fun h => h) (fun h => h) (collide_always w h ho).2.1 (collide_always w h ho).1).2

/-- Čl. 16 read to cover also workers who took up the tasks after the rulebook entered into force. -/
def worksOnAnyWorker : Norm Expert Conduct :=
  { worksOn with scope := fun w => (20211016 ≤ w.day ∧ w.day ≤ 20251016) ∧ w.applicationUnder2321 = true ∧ w.otherwiseQualified = true ∧
      w.examPassed = false }

theorem conflict_if_later_workers_too : GenuineConflict worksOnAnyWorker examRequired :=
  ⟨{ witness with inPostAtStart := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, rfl, rfl, rfl⟩, law_governs _ (by decide) rfl,
      ⟨true⟩, rfl, fun hc => Bool.noConfusion (hc rfl)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The earlier deadline of rulebook 23/21 -/

/-- Rulebook 23/21 čl. 24 (quoted above): once its 24 months are over (16. 10. 2023), whoever does the tasks must have passed. -/
def earlierDeadline : Norm Expert Conduct :=
  { source := { jurisdiction := .fbih, rank := .bylaw
                act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu"
                gazette := "Službene novine Federacije BiH 23/21", article := "čl. 24" }
    enacted := 20210325
    scope := fun w => 20231016 < w.day ∧ w.applicationUnder2321 = true
    deontic := .duty fun w c => c.doesTasks = true → w.examPassed = true }

/-- The later rulebook prevails over the earlier one, so the 24 months leave the permission of čl. 16 standing. -/
theorem later_rulebook_settles : Settled worksOn earlierDeadline := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with day := 20260101 } ⟨by decide, rfl⟩
    exact absurd h.1.2 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-! ## Controls: a reading not taken, and cases where nothing collides -/

/-- Čl. 16 as a bare time limit: within the period it asks nothing of the worker yet. -/
def bareTimeLimit : Norm Expert Conduct :=
  { worksOn with deontic := .duty fun _ _ => True }

theorem no_conflict_as_bare_time_limit : ¬ GenuineConflict bareTimeLimit examRequired :=
  fun ⟨_, ⟨_, _, hclash⟩, _⟩ => hclash ⟨false⟩ ⟨trivial, fun h => Bool.noConfusion h⟩

/-- On the wide reading of čl. 88 st. 2 the workers of an old organisation whose application is undecided are outside the conflict. -/
theorem apart_while_pending (w : Expert) (h : w.oldAuthorisationPending = true) : ¬ Collide worksOn examRequired w :=
  not_collide_of_defeated_right ⟨oldOrganisations, List.mem_singleton.2 rfl, h⟩

/-- After 16 October 2025 the rulebook no longer lets anybody work without the examination. -/
theorem apart_after_period (w : Expert) (h : 20251016 < w.day) : ¬ Collide worksOn examRequired w :=
  fun ⟨ha, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h ha.1.1.2)

end BihLaw.Findings.Bih2013
