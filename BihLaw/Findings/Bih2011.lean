import BihLaw.Defeasible

/-!
# BIH-2011: an employer with more than 30 workers entrusts the safety work to a worker with secondary education and five years of experience, without the professional examination (FBiH rulebook 34/21 čl. 5 st. 2) vs the safety worker must have passed it (Zakon o zaštiti na radu čl. 3 st. 1 tač. f, 34 st. 4)

Formalized in MH-1441. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o načinu i uvjetima
obavljanja poslova zaštite na radu kod poslodavca, 34/21, issued under ZZNR čl. 33 st. 5, published 30. 4. 2021, in force the next day (čl. 10).

* Rulebook čl. 5 st. 2: 'U djelatnostima iz stava (1) ovog člana poslodavac može da obavlja poslove zaštite na radu sam ako ima više od 30 radnika, te ukoliko
  ima zaposlenog najmanje jednog radnika koji ima najmanje srednju stručnu spremu - IV stepen tehničkog usmjerenja i najmanje pet godina radnog iskustva na
  poslovima zaštite na radu ili najmanje jednog radnika koji ima visoku stručnu spremu - VII stepen ili visoko obrazovanje prvog ciklusa … sa najmanje
  jednom godinom radnog iskustva u struci.'
* ZZNR čl. 3 st. 1 tač. f: 'radnik za zaštitu na radu je lice kojem poslodavac povjeri izvršavanje stručnih poslova sigurnosti i zaštite zdravlja na radu'.
* ZZNR čl. 34 st. 4: 'Radnik za zaštitu na radu mora biti odgovarajuće osposobljen i imati položen stručni ispit koji se odnosi na sigurnost i zaštitu zdravlja
  na radu … u skladu sa ovim zakonom.'

**Who is the safety worker.** By the definition, whoever is entrusted with the professional safety work; the rulebook uses the law's terms (čl. 2) and calls the
person of čl. 5 'stručno osoblje' (čl. 1, 6 st. 1). That the worker of čl. 5 st. 2 is the one who does the work is implied: the employer does it 'sam … ukoliko
ima zaposlenog' such a worker. Čl. 34 st. 1 speaks of employers with jobs with increased risk, but st. 4 speaks of the safety worker without that limit. If it had
the limit, no employer would be under both (`no_conflict_if_risk_only`).

**Freed from the examination.** ZZNR čl. 34 st. 6 lets the minister say who may be freed; the Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu
na radu … (83/21, 78/23) does so on a decision for persons with a degree, or staff with VI stepen already in post, and five years of experience (čl. 5 st. 2, 6 st. 2,
10). Secondary education is not enough, and the period of 48 months (čl. 20) is for employers with jobs with increased risk. The witness is under none of them.
The rulebook here is issued under čl. 33 st. 5, not čl. 34 st. 6.

**Silence on the examination.** Čl. 5 st. 2 lists what the worker needs and does not name the examination, while čl. 8 st. 2 of the same rulebook asks the safety
workers of employers with increased risk for it. So the list is read as complete. Read as adding to the law's conditions, it collides with nothing
(`no_conflict_if_cumulative`).

St. 3 (one more such worker for every further 500) asks for more workers of the same kind and does not matter here. The witness has 50.
-/

namespace BihLaw.Findings.Bih2011

open BihLaw

structure Employer where
  workers : Nat
  /-- jobs with increased risk, found by the risk assessment -/
  riskJobs : Bool
  deriving Repr

inductive Education where
  /-- secondary, IV stepen, technical -/
  | secondaryTechnical
  /-- VII stepen or first cycle, in a field matching the employer's activity -/
  | degree
  | other
  deriving DecidableEq, Repr

/-- The worker whom the employer entrusts with the professional safety work (the conduct is the choice). -/
structure Worker where
  education : Education
  yearsInSafetyWork : Nat
  yearsInProfession : Nat
  /-- 'odgovarajuće osposobljen' -/
  trained : Bool
  passedExam : Bool
  /-- freed from the examination by decision (ZZNR čl. 34 st. 6) -/
  freedFromExam : Bool
  deriving DecidableEq, Repr

/-- The conditions of rulebook čl. 5 st. 2. -/
def Qualifies (w : Worker) : Prop :=
  (w.education = .secondaryTechnical ∧ 5 ≤ w.yearsInSafetyWork) ∨ (w.education = .degree ∧ 1 ≤ w.yearsInProfession)

/-- The conditions of ZZNR čl. 34 st. 4 with st. 6. -/
def Lawful (w : Worker) : Prop := w.trained = true ∧ (w.passedExam = true ∨ w.freedFromExam = true)

/-- Rulebook čl. 5 st. 2 (quoted above). Conditions: any activity (st. 1 adds 'kao i u drugim djelatnostima' to its list); more than 30 workers; no jobs with increased
risk (st. 1, and čl. 8 and 9 for the employers that have them). Allowed: the employer does the work through a worker who meets the listed conditions. -/
def ownWorker : Norm Employer Worker :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca",
        gazette := "Službene novine Federacije BiH 34/21", article := "čl. 5 st. 2" }
    enacted := 20210501
    scope := fun s => 30 < s.workers ∧ s.riskJobs = false
    deontic := .permission fun _ w => Qualifies w }

/-- ZZNR čl. 34 st. 4 with čl. 3 st. 1 tač. f (quoted above). It binds every employer that entrusts a worker with the work, so there is no condition on the
employer. Compliant: the worker is trained and has passed the examination or was freed from it. -/
def examined : Norm Employer Worker :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
        gazette := "Službene novine Federacije BiH 79/20", article := "čl. 34 st. 4" }
    enacted := 20201107
    scope := fun _ => True
    deontic := .duty fun _ w => Lawful w }

/-- A trading company with 50 workers and no job with increased risk. -/
def witness : Employer := { workers := 50, riskJobs := false }

/-- A technician with six years in safety work, trained, without the examination and not freed from it. -/
def technician : Worker :=
  { education := .secondaryTechnical, yearsInSafetyWork := 6, yearsInProfession := 6, trained := true, passedExam := false, freedFromExam := false }

theorem technician_not_lawful : ¬ Lawful technician :=
  fun h => h.2.elim (fun e => Bool.false_ne_true e) (fun e => Bool.false_ne_true e)

/-- The witness in words: a trading company with 50 workers and no job with increased risk entrusts its safety work to a technician with secondary education and
six years in such work, who has not passed the professional examination. The rulebook allows it; under the law whoever is entrusted with that work must have
passed the examination. -/
theorem conflict : GenuineConflict ownWorker examined :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      technician, Or.inl ⟨rfl, by decide⟩, technician_not_lawful⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Readings not taken -/

/-- Rulebook čl. 5 st. 2 if its conditions were added to those of the law. -/
def ownWorkerCumulative : Norm Employer Worker :=
  { ownWorker with deontic := .permission fun _ w => Qualifies w ∧ Lawful w }

theorem no_conflict_if_cumulative : ¬ GenuineConflict ownWorkerCumulative examined :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hw => hw.2 hw.1.2

/-- ZZNR čl. 34 st. 4 if it spoke only of the workers of st. 1. -/
def examinedIfRisk : Norm Employer Worker :=
  { examined with scope := fun s => s.riskJobs = true }

theorem no_conflict_if_risk_only : ¬ GenuineConflict ownWorker examinedIfRisk :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (Eq.trans (Eq.symm h.1.1.2) h.2.1.1)

end BihLaw.Findings.Bih2011
