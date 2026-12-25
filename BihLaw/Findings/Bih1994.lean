import BihLaw.Defeasible

/-!
# BIH-1994: an employer with up to 30 workers and jobs with increased risk does the safety work itself (FBiH Zakon o zaštiti na radu čl. 33 st. 4) vs designates a worker for it (čl. 34 st. 1): no conflict

Formalized in MH-1439. **Rejected.** "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rulebook": Pravilnik o načinu i
uvjetima obavljanja poslova zaštite na radu kod poslodavca, Službene novine Federacije BiH 34/21, issued under ZZNR čl. 33 st. 5, published 30. 4. 2021, in
force the next day (čl. 10).

* ZZNR čl. 33 st. 4: 'Poslove zaštite na radu poslodavac može da obavlja sam u djelatnostima trgovine, ugostiteljstva i turizma, … ako ima do 30 radnika.'
* ZZNR čl. 33 st. 5: 'Federalni ministar propisat će … način i uvjete obavljanja poslova zaštite na radu kod poslodavca u zavisnosti od rizika, djelatnosti i
  broja radnika.'
* Rulebook čl. 5 st. 1: 'Poslove zaštite na radu poslodavac može da obavlja sam u djelatnostima trgovine, … ako ima do 30 radnika, te ukoliko je internim
  aktom o zaštiti na radu, a na osnovu akta o procjeni rizika, utvrđeno da kod poslodavca ne postoje poslovi sa povećanim rizikom.'
* ZZNR čl. 34 st. 1: 'Poslodavac kod kojeg postoje poslovi sa povećanim rizikom određuje jednog ili više radnika koji će obavljati poslove vezane za
  sprječavanje rizika na radu i zaštitu zdravlja radnika.' Repeated in rulebook čl. 8 st. 1.
* ZZNR čl. 3 st. 1 tač. m: jobs with increased risk are 'poslovi utvrđeni aktom o procjeni rizika …'.

**Why there is no conflict.** The law does not leave the permission of st. 4 without conditions of risk: the next paragraph of the same article has the minister
set the conditions of doing the safety work 'kod poslodavca' by risk, activity and number of workers. Activity and number are the two measures of st. 4, so st. 5
reaches the case of st. 4, and risk is the measure it adds. The minister used the power: the employer may do the work itself only if no job with increased risk
was found. That is an exception with a basis in the law, not a bylaw against the law. It removes the permission exactly where čl. 34 st. 1 governs
(`never_both`).

**What the rejection rests on.** If st. 5 did not reach st. 4, or before the rulebook entered into force, the two paragraphs would collide and nothing would
order them (`conflict_without_condition`). Even then there would be no collision if 'sam' meant only 'without an authorised organisation' (st. 2), so that the
designated worker is the employer's own way of doing the work (`no_conflict_if_in_house`). For an employer who is a legal person that is the natural reading.

That the same paragraph of the rulebook also opens 'druge djelatnosti' to the employer (BIH-2009) is another question: there it goes beyond st. 4.
-/

namespace BihLaw.Findings.Bih1994

open BihLaw

/-- What the risk assessment (ZZNR čl. 23 st. 2, 3 st. 1 tač. m) says, on which the internal act rests (čl. 23 st. 1, 57 st. 2). -/
inductive Assessment where
  | notMade
  /-- it found jobs with increased risk -/
  | riskJobs
  /-- it found none, and the internal act says so -/
  | noRiskJobs
  deriving DecidableEq, Repr

structure Employer where
  /-- one of the activities listed in čl. 33 st. 4 -/
  listedActivity : Bool
  workers : Nat
  assessment : Assessment
  deriving Repr

/-- Who does the safety work, risk prevention included. -/
inductive Performer where
  /-- the employer in person, nobody designated -/
  | personally
  /-- a worker the employer designated for it (čl. 34 st. 1) -/
  | designatedWorker
  /-- an authorised organisation (čl. 33 st. 2) -/
  | organisation
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article := article }

/-- The condition of rulebook čl. 5 st. 1, set under ZZNR čl. 33 st. 5: no permission unless it was established that there are no jobs with increased risk. -/
def riskCondition : Exception Employer :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca",
        gazette := "Službene novine Federacije BiH 34/21", article := "čl. 5 st. 1" }
    holds := fun s => s.assessment ≠ .noRiskJobs }

/-- ZZNR čl. 33 st. 4. Conditions: a listed activity, up to 30 workers. Exception: `riskCondition`. Allowed: the employer does the work in person. -/
def alone : Norm Employer Performer :=
  { source := src "čl. 33 st. 4"
    enacted := 20201107
    scope := fun s => s.listedActivity = true ∧ s.workers ≤ 30
    exceptions := [riskCondition]
    deontic := .permission fun _ c => c = .personally }

/-- ZZNR čl. 34 st. 1. Condition: there are jobs with increased risk. Compliant: a designated worker does the work. -/
def designate : Norm Employer Performer :=
  { source := src "čl. 34 st. 1"
    enacted := 20201107
    scope := fun s => s.assessment = .riskJobs
    deontic := .duty fun _ c => c = .designatedWorker }

/-- No employer is under both. -/
theorem never_both (s : Employer) : ¬ (alone.applies s ∧ designate.applies s) := by
  intro ⟨ha, hd⟩
  refine ha.2 riskCondition (List.Mem.head _) ?_
  intro h
  exact Assessment.noConfusion (Eq.trans (Eq.symm hd.1) h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict alone designate :=
  fun ⟨s, h, _⟩ => never_both s ⟨h.1, h.2.1⟩

/-- Neither norm is empty: a shop with eight workers and no job with increased risk; the same shop with a forklift driver's job found to be one. -/
theorem both_live : alone.applies ⟨true, 8, .noRiskJobs⟩ ∧ designate.applies ⟨true, 8, .riskJobs⟩ :=
  ⟨⟨⟨rfl, by decide⟩, fun e he => by cases List.mem_singleton.1 he; exact fun h => h rfl⟩, Norm.applies_of_no_exceptions rfl rfl⟩

/-! ## Readings not taken -/

/-- Čl. 33 st. 4 without the minister's condition. -/
def aloneWithoutCondition : Norm Employer Performer := { alone with exceptions := [] }

/-- Without that condition the paragraphs collide for a shopkeeper with eight workers and a job with increased risk who does the work in person, and
neither is the special one: the conditions cross. -/
theorem conflict_without_condition : GenuineConflict aloneWithoutCondition designate :=
  ⟨⟨true, 8, .riskJobs⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, .personally, rfl, fun h => Performer.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, 8, .noRiskJobs⟩) ⟨rfl, by decide⟩ (fun h => Assessment.noConfusion h))
      (not_moreSpecific_of (t := ⟨false, 8, .riskJobs⟩) rfl (fun h => Bool.false_ne_true h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- 'Sam' as 'without an authorised organisation': where jobs with increased risk exist, that way of doing the work is the designated worker. -/
def inHouse : Norm Employer Performer :=
  { aloneWithoutCondition with
    deontic := .permission fun s c => c ≠ .organisation ∧ (s.assessment = .riskJobs → c = .designatedWorker) }

theorem no_conflict_if_in_house : ¬ GenuineConflict inHouse designate :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hc => hc.2 (hc.1.2 h.2.1.1)

end BihLaw.Findings.Bih1994
