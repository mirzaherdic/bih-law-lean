import BihLaw.Defeasible

/-!
# BIH-2009, cross-check (MH-1781)

Written from the claim and the articles, before the first module was opened.

* Rulebook 34/21 čl. 5 st. 1: an employer with up to 30 workers may do the safety work itself in the listed
  activities "kao i u drugim djelatnostima", if no jobs with increased risk exist.
* Law 79/20 čl. 33 st. 2 and 4: without professional staff the employer engages an authorised organisation; only
  in the listed activities may an employer with up to 30 workers do the work itself.

**Reading.** Čl. 33 st. 2 speaks of work that "u nedostatku stručnog osoblja … ne mogu organizovati kod
poslodavca". It is read with st. 4: who may do the work without professional staff is what st. 4 says, so for
everybody else the lack of staff means that the work cannot be organised at the employer. Were the words a question
of fact (whether the employer manages anyway), st. 4 would allow nothing that st. 2 does not leave free already.
The factual reading is proved as a control (`no_collision_if_factual`).
-/

namespace BihLaw.Findings.Bih2009CrossCheck

open BihLaw

/-- An employer (čl. 3 st. 1 tač. a of the law) that has to organise its safety work (čl. 33 st. 1). -/
structure Employer where
  /-- Number of workers. -/
  workers : Nat
  /-- Its activity is one of those both articles list: trade, catering and tourism, financial, technical and
  business services, education, science and information, health and social care, housing and utilities. -/
  listedActivity : Bool
  /-- The internal act, on the basis of the risk assessment, establishes that no jobs with increased risk exist. -/
  actFindsNoIncreasedRisk : Bool
  /-- It has professional staff for safety at work. -/
  professionalStaff : Bool
  /-- As a matter of fact it manages to have the work done in house, with or without such staff. -/
  managesInHouse : Bool

/-- How the safety work is done. -/
inductive Conduct where
  | doesItself
  | engagesOrganisation
  deriving DecidableEq

def rulebookAct : String :=
  "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca"
def lawAct : String := "Zakon o zaštiti na radu"

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := rulebookAct,
    gazette := "Službene novine Federacije BiH 34/21", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := lawAct,
    gazette := "Službene novine Federacije BiH 79/20", article }

/-- Rulebook čl. 6 st. 1: "Ako se u nedostatku stručnog osoblja iz člana 5. ovog pravilnika poslovi iz oblasti
zaštite na radu ne mogu organizovati kod poslodavca, poslodavac iz člana 5. ovog pravilnika će angažovati
ovlaštenu organizaciju". It names every employer of čl. 5, those of st. 1 too. Čl. 5 st. 1 asks for no
professional staff, so for them it takes only the employer that does not manage the work itself. -/
def notManaged : Exception Employer :=
  { source := rulebookSource "čl. 6 st. 1"
    holds := fun e => e.professionalStaff = false ∧ e.managesInHouse = false }

/-- Rulebook čl. 5 st. 1: "Poslove zaštite na radu poslodavac može da obavlja sam u djelatnostima trgovine, … i u
stambeno-komunalnim djelatnostima, kao i u drugim djelatnostima, ako ima do 30 radnika, te ukoliko je internim
aktom o zaštiti na radu, a na osnovu akta o procjeni rizika, utvrđeno da kod poslodavca ne postoje poslovi sa
povećanim rizikom." Any activity will do, so none is a condition. In force 1. 5. 2021 (čl. 10). -/
def a : Norm Employer Conduct :=
  { source := rulebookSource "čl. 5 st. 1"
    enacted := 20210501
    scope := fun e => e.workers ≤ 30 ∧ e.actFindsNoIncreasedRisk = true
    exceptions := [notManaged]
    deontic := .permission fun _ c => c = .doesItself }

/-- Law čl. 33 st. 4: "Poslove zaštite na radu poslodavac može da obavlja sam u djelatnostima trgovine, … i u
stambeno-komunalnim djelatnostima, ako ima do 30 radnika." -/
def smallListed : Exception Employer :=
  { source := lawSource "čl. 33 st. 4"
    holds := fun e => e.listedActivity = true ∧ e.workers ≤ 30 }

/-- Law čl. 33 st. 2: "Ako se u nedostatku stručnog osoblja poslovi zaštite i prevencije ne mogu organizovati kod
poslodavca, poslodavac će angažovati ovlaštenu organizaciju za zaštitu na radu." In force 7. 11. 2020 (čl. 93). -/
def b : Norm Employer Conduct :=
  { source := lawSource "čl. 33 st. 2"
    enacted := 20201107
    scope := fun e => e.professionalStaff = false
    exceptions := [smallListed]
    deontic := .duty fun _ c => c = .engagesOrganisation }

/-- A joinery with 10 workers, no jobs with increased risk and no professional staff, whose owner does the work. -/
def witness : Employer :=
  { workers := 10, listedActivity := false, actFindsNoIncreasedRisk := true,
    professionalStaff := false, managesInHouse := true }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by simp [a, b, rulebookSource, lawSource]) (fun h => h) (fun h => h)

/-- **BIH-2009.** The joinery falls under čl. 5 st. 1 of the rulebook ("i u drugim djelatnostima", up to 30
workers, no increased risk), which lets it do the safety work itself. It has no professional staff and its activity
is not in čl. 33 st. 4 of the law, so čl. 33 st. 2 has it engage an authorised organisation. A bylaw against
the law it executes is settled by no reconciling rule. -/
theorem conflict : GenuineConflict a b := by
  refine ⟨witness, ⟨?_, ?_, .doesItself, rfl, ?_⟩, unsettled⟩
  · simp [Norm.applies, a, notManaged, witness]
  · simp [Norm.applies, b, smallListed, witness]
  · intro h; cases h

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails b a witness := by
  refine ⟨?_, ?_, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  · simp [Norm.applies, b, smallListed, witness]
  · simp [Norm.applies, a, notManaged, witness]
  · intro β h
    cases β with
    | specialis => exact absurd h.2.1 (by simp [SameRank, a, b, rulebookSource, lawSource])
    | posterior => exact absurd h.2.1 (by simp [SameRank, a, b, rulebookSource, lawSource])
    | superior =>
      rcases h.1 with h | h | h
      · exact absurd h.2 (by decide)
      · exact absurd h.1 (by simp [a, rulebookSource])
      · exact h
    | express =>
      rcases h with h | h
      · exact h
      · exact h.1

/-- Control: in a listed activity nothing collides, the law gives the same permission. -/
theorem no_collision_if_listed (e : Employer) (h : e.listedActivity = true) : ¬ Collide a b e := by
  intro ⟨ha, hb, _⟩
  exact hb.2 smallListed (by simp [b]) ⟨h, ha.1.1⟩

/-- Čl. 33 st. 2 on the other reading: the duty arises only where the employer does not in fact manage. -/
def bFactual : Norm Employer Conduct :=
  { b with scope := fun e => e.professionalStaff = false ∧ e.managesInHouse = false }

/-- Control: on that reading čl. 6 st. 1 of the rulebook orders the same as the law and nothing collides. -/
theorem no_collision_if_factual (e : Employer) : ¬ Collide a bFactual e := by
  intro ⟨ha, hb, _⟩
  exact ha.2 notManaged (by simp [a]) hb.1

end BihLaw.Findings.Bih2009CrossCheck
