import BihLaw.Defeasible

/-!
# BIH-2012: a safety worker without the professional examination: 48 months to pass it (FBiH rulebook 83/21, 78/23 čl. 20) vs must have passed it (FBiH Zakon o zaštiti na radu čl. 34 st. 4)

Formalized in MH-1442. The law (Službene novine Federacije BiH 79/20, published 30. 10. 2020) is in force since 7. 11. 2020 (čl. 93). The rulebook,
issued under its čl. 34 st. 6, was published on 15. 10. 2021 and is in force since the next day (čl. 21). Its čl. 20 gave 24 months, until
16. 10. 2023; 78/23 (published 11. 10. 2023) made them 48, until 16. 10. 2025.

* Rulebook čl. 20: 'Radnici koji obavljaju poslove radnika za zaštitu na radu kod poslodavaca kod kojih postoje poslovi sa povećanim rizikom, bit
  će u obavezi da stručni ispit polože najkasnije u roku od 48 mjeseci od dana stupanja na snagu ovog pravilnika.'
* Law čl. 34 st. 4: 'Radnik za zaštitu na radu mora biti odgovarajuće osposobljen i imati položen stručni ispit … u skladu sa ovim zakonom.'
* Law čl. 34 st. 6: the minister prescribes, among others, 'uvjete pod kojim određena lica mogu biti oslobođena obaveze polaganja stručnog ispita'.

**Čl. 20 as a permission.** It speaks to workers who do the work ('koji obavljaju poslove') and makes the examination due only at the end of the
period. Without it they would have to stop, since čl. 5 st. 1 tač. c of the rulebook lets only a person with the examination do the work (st. 2 aside). So
it lets them work on until the period ends. Read as a bare time limit that says nothing of the work meanwhile, it would not collide
(`no_conflict_as_bare_time_limit`), but would then have no use for the workers it names.

**Whom čl. 20 covers.** The norm is limited to those who did the work when the rulebook entered into force, as a transitional clause suggests. If it
also covers workers assigned later, the conflict stays (`conflict_if_later_workers_too`).

**The release of čl. 34 st. 6** is an exception to st. 4. The rulebook uses it in čl. 6 st. 2, 9 and 10: a decision on request, for persons with five
years of experience. Čl. 20 is no release: it says the workers must pass the examination. If a postponement for all counted as a release of
'određena lica', nothing would collide (`no_conflict_if_postponement_is_release`).

**No transitional clause in the law.** Čl. 87–91 give time for the employers' general acts, the organisations' applications and the bylaws, none for the
examination of safety workers. That it could not be sat before the rulebook existed excuses at most the first months; the witness is in 2024.

**Priority.** A bylaw against its law: not settled. 'U skladu sa ovim zakonom' (st. 4) refers to the law itself and does not yield to the rulebook.
-/

namespace BihLaw.Findings.Bih2012

open BihLaw

/-- A worker to whom an employer has entrusted the professional safety work (law čl. 3 st. 1 tač. f), on a given day. -/
structure SafetyWorker where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- the employer has jobs with increased risk (law čl. 34 st. 1) -/
  increasedRisk : Bool
  /-- did this work when the rulebook entered into force -/
  inPostAtStart : Bool
  /-- meets the other conditions of rulebook čl. 5 (degree and experience) -/
  otherwiseQualified : Bool
  examPassed : Bool
  /-- freed from the examination by a decision (rulebook čl. 10, law čl. 34 st. 6) -/
  released : Bool
  deriving Repr

structure Conduct where
  /-- does the work of a safety worker on that day -/
  doesSafetyWork : Bool
  deriving Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu, programu, sadržaju, načinu i troškovima polaganja stručnog ispita"
    gazette := "Službene novine Federacije BiH 83/21, 78/23", article }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu", gazette := "Službene novine Federacije BiH 79/20", article }

/-- The period of čl. 20: from 16. 10. 2021 to 16. 10. 2025. -/
def inPeriod (w : SafetyWorker) : Prop := 20211016 ≤ w.day ∧ w.day ≤ 20251016

/-- Rulebook čl. 20 (quoted above). Conditions encoded: the period runs; an employer with jobs with increased risk; the worker did the work when the
rulebook entered into force; the other conditions of čl. 5 are met (čl. 20 postpones only the examination); the examination is not passed and no
decision frees the worker from it. Allowed: doing the work. -/
def worksOn : Norm SafetyWorker Conduct :=
  { source := rulebookSrc "čl. 20"
    enacted := 20211016
    scope := fun w => inPeriod w ∧ w.increasedRisk = true ∧ w.inPostAtStart = true ∧ w.otherwiseQualified = true ∧
      w.examPassed = false ∧ w.released = false
    deontic := .permission fun _ c => c.doesSafetyWork = true }

/-- Law čl. 34 st. 6 (quoted above): persons freed from the examination. -/
def release : Exception SafetyWorker :=
  { source := lawSrc "čl. 34 st. 6", holds := fun w => w.released = true }

/-- Law čl. 34 st. 4 (quoted above) with čl. 3 st. 1 tač. f. Conditions encoded: the law is in force; the person is a safety worker (the situation
type). The law's words do not limit st. 4 to employers with jobs with increased risk; the witness has them, so nothing turns on it.
Exception: st. 6. Compliant: whoever does the work has passed the examination. -/
def examRequired : Norm SafetyWorker Conduct :=
  { source := lawSrc "čl. 34 st. 4"
    enacted := 20201107
    scope := fun w => 20201107 ≤ w.day
    exceptions := [release]
    deontic := .duty fun w c => c.doesSafetyWork = true → w.examPassed = true }

theorem law_governs (w : SafetyWorker) (h : 20201107 ≤ w.day) (hr : w.released = false) : examRequired.applies w := by
  refine ⟨h, fun e he hh => ?_⟩
  cases List.mem_singleton.1 he
  exact Bool.noConfusion (hr.symm.trans hh)

/-- Wherever čl. 20 lets the worker work on, the law forbids it. -/
theorem collide_always (w : SafetyWorker) (h : worksOn.scope w) : Collide worksOn examRequired w := by
  obtain ⟨⟨h1, h2⟩, h3, h4, h5, h6, h7⟩ := h
  exact ⟨Norm.applies_of_no_exceptions rfl ⟨⟨h1, h2⟩, h3, h4, h5, h6, h7⟩, law_governs w (by omega) h7,
    ⟨true⟩, rfl, fun hc => Bool.noConfusion (h6.symm.trans (hc rfl))⟩

/-- 1 March 2024: in post since before the rulebook, qualified but for the examination. -/
def witness : SafetyWorker :=
  { day := 20240301, increasedRisk := true, inPostAtStart := true, otherwiseQualified := true, examPassed := false, released := false }

/-- The witness in words: a foundry's safety worker, an engineer in that post since before October 2021, has neither passed the examination nor been
freed from it. On 1 March 2024 the worker does the safety work. The rulebook gives until 16 October 2025 to pass; the law requires a safety worker
to have passed. A bylaw against its law is not settled by any reconciling rule. -/
theorem conflict : GenuineConflict worksOn examRequired :=
  ⟨witness, collide_always witness ⟨⟨by decide, by decide⟩, rfl, rfl, rfl, rfl, rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply; that makes čl. 20 unlawful and does not settle the pair. -/
theorem law_prevails (w : SafetyWorker) (h : worksOn.scope w) : Prevails examRequired worksOn w :=
  (superior_beats_posterior (a := examRequired) (b := worksOn) rfl (by decide) (fun h => h) (fun h => h) (collide_always w h).2.1 (collide_always w h).1).2

/-- Čl. 20 read to cover also workers assigned after the rulebook entered into force. -/
def worksOnAnyWorker : Norm SafetyWorker Conduct :=
  { worksOn with scope := fun w => inPeriod w ∧ w.increasedRisk = true ∧ w.otherwiseQualified = true ∧ w.examPassed = false ∧ w.released = false }

theorem conflict_if_later_workers_too : GenuineConflict worksOnAnyWorker examRequired :=
  ⟨{ witness with inPostAtStart := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by decide⟩, rfl, rfl, rfl, rfl⟩, law_governs _ (by decide) rfl,
      ⟨true⟩, rfl, fun hc => Bool.noConfusion (hc rfl)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: readings not taken, and cases where nothing collides -/

/-- Čl. 20 as a bare time limit: within the period it asks nothing of the worker yet. -/
def bareTimeLimit : Norm SafetyWorker Conduct :=
  { worksOn with deontic := .duty fun _ _ => True }

theorem no_conflict_as_bare_time_limit : ¬ GenuineConflict bareTimeLimit examRequired :=
  fun ⟨_, ⟨_, _, hclash⟩, _⟩ => hclash ⟨false⟩ ⟨trivial, fun h => Bool.noConfusion h⟩

/-- The law's duty if the postponement of čl. 20 counted as a release under čl. 34 st. 6. -/
def examRequiredUnlessPostponed : Norm SafetyWorker Conduct :=
  { examRequired with exceptions := [release, { source := lawSrc "čl. 34 st. 6", holds := worksOn.scope }] }

theorem no_conflict_if_postponement_is_release : ¬ GenuineConflict worksOn examRequiredUnlessPostponed :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ha.1

/-- After 16 October 2025 the rulebook no longer lets anybody work without the examination. -/
theorem apart_after_period (w : SafetyWorker) (h : 20251016 < w.day) : ¬ Collide worksOn examRequired w :=
  fun ⟨ha, _⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h ha.1.1.2)

/-- A worker freed by a decision is outside the law's duty. -/
theorem apart_if_released (w : SafetyWorker) (h : w.released = true) : ¬ Collide worksOn examRequired w :=
  not_collide_of_defeated_right ⟨release, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih2012
