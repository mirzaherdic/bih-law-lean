import BihLaw.Defeasible

/-!
# BIH-2010, cross-check (MH-1781)

Written from the claim and the articles, before the first module was opened.

* Rulebook 34/21 čl. 9: an employer with jobs with increased risk may engage an authorised organisation *only* for
  the professional tasks that need a licence under the law (čl. 64 st. 1 of the law).
* Law 79/20 čl. 33 st. 2: an employer at which the safety work cannot be organised for lack of professional staff
  engages an authorised organisation, whatever its risks.

**Reading.** Čl. 33 st. 2 has the organisation engaged for "poslovi zaštite i prevencije", the work that could not be
organised at the employer: all of it, not the four licensed groups alone (čl. 35 st. 1 shows how much more there is).
Čl. 34 st. 1 of the law obliges an employer with such jobs to appoint a worker for the work. It does not say that
čl. 33 st. 2 is then out of play, and the two duties can be met together, so it is no exception here. The
reading that it displaces čl. 33 st. 2 is proved as a control (`no_collision_if_art34_displaces`).

**Changed after the comparison.** The blind version had "ne mogu organizovati" as a plain fact of the employer. It is
an open term (`docs/method/formalizing.md`, "Open terms") and now a hypothesis of `conflict`, as in the first module.
-/

namespace BihLaw.Findings.Bih2010CrossCheck

open BihLaw

/-- Safety work: the four groups of čl. 64 st. 1 of the law, and work of čl. 35 st. 1 outside them. -/
inductive Task where
  /-- Čl. 64 st. 1 tač. a: periodic examinations of hazards and the microclimate. -/
  | examineHazards
  /-- Čl. 64 st. 1 tač. b: periodic examinations of means of work and protective equipment. -/
  | examineEquipment
  /-- Čl. 64 st. 1 tač. c: training of workers for safe work. -/
  | trainWorkers
  /-- Čl. 64 st. 1 tač. d: risk assessment. -/
  | assessRisk
  /-- Čl. 35 st. 1 tač. d: "unutrašnji nadzor nad primjenom mjera zaštite na radu". -/
  | internalSupervision
  /-- Čl. 35 st. 1 tač. c: "izrada plana i programa mjera zaštite na radu". -/
  | planMeasures
  deriving DecidableEq

/-- Law čl. 64 st. 1: "federalni ministar izdaje dozvolu za obavljanje sljedećih stručnih poslova: a) … d)". -/
def Task.licensed : Task → Bool
  | .examineHazards | .examineEquipment | .trainWorkers | .assessRisk => true
  | .internalSupervision | .planMeasures => false

/-- An employer that has to organise its safety work. -/
structure Employer where
  workers : Nat
  /-- Its activity is one of those čl. 33 st. 4 of the law lists. -/
  listedActivity : Bool
  /-- Jobs with increased risk exist, as the risk assessment and the internal act establish (čl. 3 st. 1 tač. m, čl. 57). -/
  increasedRisk : Bool
  /-- It has professional staff for safety at work. -/
  professionalStaff : Bool

/-- The tasks for which the employer engages an authorised organisation. -/
abbrev Conduct := Task → Bool

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca"
    gazette := "Službene novine Federacije BiH 34/21", article := "čl. 9" }

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

/-- When the work cannot be organised at an employer without professional staff. -/
def cannotOrganise : OpenTerm Employer :=
  { term := "poslovi zaštite i prevencije ne mogu organizovati kod poslodavca"
    source := lawSource "čl. 33 st. 2"
    decidedBy := "the labour inspectorate, under court review"
    why := "the law does not say when the work cannot be organised at an employer without professional staff" }

/-- Rulebook čl. 9: "Poslodavac kod kojeg postoje poslovi sa povećanim rizikom može angažovati ovlaštenu organizaciju
za zaštitu na radu samo za obavljanje stručnih poslova iz oblasti zaštite na radu za koje se izdaje posebno
ovlaštenje u skladu sa Zakonom." "Samo" forbids engaging it for anything else. In force 1. 5. 2021. -/
def a : Norm Employer Conduct :=
  { source := rulebookSource
    enacted := 20210501
    scope := fun e => e.increasedRisk = true
    deontic := .duty fun _ c => ∀ t, c t = true → t.licensed = true }

/-- Law čl. 33 st. 4: employers with up to 30 workers in the listed activities may do the work themselves. -/
def smallListed : Exception Employer :=
  { source := lawSource "čl. 33 st. 4"
    holds := fun e => e.listedActivity = true ∧ e.workers ≤ 30 }

/-- Law čl. 33 st. 2: "Ako se u nedostatku stručnog osoblja poslovi zaštite i prevencije ne mogu organizovati kod
poslodavca, poslodavac će angažovati ovlaštenu organizaciju za zaštitu na radu." In force 7. 11. 2020. -/
def b : Norm Employer Conduct :=
  { source := lawSource "čl. 33 st. 2"
    enacted := 20201107
    scope := fun e => e.professionalStaff = false ∧ cannotOrganise.Holds e
    exceptions := [smallListed]
    deontic := .duty fun _ c => ∀ t, c t = true }

/-- A foundry with 80 workers and jobs with increased risk that has no professional staff for safety at work. -/
def witness : Employer :=
  { workers := 80, listedActivity := false, increasedRisk := true, professionalStaff := false }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by simp [a, b, rulebookSource, lawSource]) (fun h => h) (fun h => h)

/-- **BIH-2010.** The foundry has jobs with increased risk, so čl. 9 of the rulebook lets it engage an authorised
organisation for the licensed tasks only. If for lack of staff the work cannot be organised there, čl. 33 st. 2 of the law has it
engage the organisation for the work, internal supervision included, which needs no licence. No engagement meets both. -/
theorem conflict (h : Determined [cannotOrganise] witness) : GenuineConflict a b := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · simp [Norm.applies, a, witness]
  · exact ⟨⟨rfl, h _ (List.mem_singleton.2 rfl)⟩, by simp [b, smallListed, witness]⟩
  · intro c ⟨h, g⟩
    exact absurd (h .internalSupervision (g .internalSupervision)) (by decide)

/-- Čl. 33 st. 2 with čl. 34 st. 1 read as a special rule that keeps the work of employers with increased risk
with a worker of their own ("Poslodavac kod kojeg postoje poslovi sa povećanim rizikom određuje jednog ili više
radnika koji će obavljati poslove vezane za sprječavanje rizika na radu i zaštitu zdravlja radnika"). -/
def bDisplaced : Norm Employer Conduct :=
  { b with exceptions := [smallListed, { source := lawSource "čl. 34 st. 1", holds := fun e => e.increasedRisk = true }] }

/-- Control: on that reading the law has no duty to engage the organisation here and nothing collides. -/
theorem no_collision_if_art34_displaces (e : Employer) : ¬ Collide a bDisplaced e := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (by simp [bDisplaced]; exact Or.inr rfl) ha.1

/-- Čl. 33 st. 2 with the engagement limited to what the organisation is licensed for. -/
def bLicensedOnly : Norm Employer Conduct :=
  { b with deontic := .duty fun _ c => ∀ t, t.licensed = true → c t = true }

/-- Control: on that reading an engagement for exactly the licensed tasks meets both. -/
theorem no_collision_if_licensed_only (e : Employer) : ¬ Collide a bLicensedOnly e := by
  intro ⟨_, _, h⟩
  exact h Task.licensed ⟨fun _ ht => ht, fun _ ht => ht⟩

end BihLaw.Findings.Bih2010CrossCheck
