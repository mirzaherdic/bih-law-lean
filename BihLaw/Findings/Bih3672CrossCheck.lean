import BihLaw.Defeasible

/-!
# BIH-3672, cross-check (MH-2728): supervision beside the educational centre, for offences in concurrence

Written from the articles, before the first module was opened.

Brčko Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (44/11):

* čl. 36 st. 5: 'Uz odluku o upućivanju u vaspitni centar sud može izreći i neku od mjera pojačanog nadzora.'
* čl. 48 st. 1: 'Ako je maloljetnik učinio više krivičnih djela u sticaju, a sud odluči da izrekne vaspitnu mjeru, cijeni jedinstveno sva djela i izriče samo
  jednu vaspitnu mjeru, osim u slučaju predviđenom u članu 40 stavu 1 ovog zakona.' St. 2: the same where a further offence is found after a measure was imposed.
* čl. 40 st. 1: 'Pri izricanju neke od vaspitnih mjera pojačanog nadzora …, sud može maloljetniku odrediti jednu ili više posebnih obaveza …'
* čl. 32 st. 1: the educational measures are a) reprimand, special obligations, 'upućivanje u vaspitni centar'; b) 'mjere pojačanog nadzora'; c) institutional ones.

So the centre and supervision are two measures of the list, each on its own. Čl. 48 st. 1 names one exception, supervision with special obligations, and not čl. 36 st. 5.

**Which prevails?** The conditions cross: čl. 36 st. 5 also covers one offence, čl. 48 st. 1 also covers every other measure. No clause orders them. The opposite
reading, that the closed exception of čl. 48 st. 1 is a limit on čl. 36 st. 5, is `no_conflict_if_limit`. Against it: čl. 48 st. 1 keeps its own content without it
(one measure for all the offences together, not one for each), so it need not reach a pair of measures the law itself joins.
-/

namespace BihLaw.Findings.Bih3672CrossCheck

/-- A court deciding on an educational measure for a juvenile (čl. 2 st. 3: 14 to 18 at the time of the offence). -/
structure Case where
  /-- The offences judged, with those of čl. 48 st. 2. -/
  offences : Nat
  /-- The court decides to impose an educational measure and no juvenile imprisonment (čl. 48 st. 1, 52 st. 1). -/
  educationalMeasure : Bool
  /-- The court refers the juvenile to an educational centre (čl. 36 st. 1). -/
  centreDecided : Bool
  /-- The ground of one of the supervision measures is there (čl. 37 st. 1, 38 st. 1, 39 st. 1). -/
  supervisionGround : Bool

/-- What the court imposes, by the list of čl. 32 st. 1. -/
structure Imposed where
  centre : Bool
  supervision : Bool
  specialObligations : Bool
  /-- How many of the other measures. -/
  others : Nat

def Imposed.count (c : Imposed) : Nat :=
  c.centre.toNat + c.supervision.toNat + c.specialObligations.toNat + c.others

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- Čl. 36 st. 5. Conditions: an educational measure is imposed, it is the centre, and one of the supervision measures has its ground. Content: the court may
impose both. -/
def supervisionBesideCentre : Norm Case Imposed :=
  { source := source "čl. 36 st. 5"
    scope := fun s => 1 ≤ s.offences ∧ s.educationalMeasure = true ∧ s.centreDecided = true ∧ s.supervisionGround = true
    deontic := .permission fun _ c =>
      c.centre = true ∧ c.supervision = true ∧ c.specialObligations = false ∧ c.others = 0 }

/-- Čl. 48 st. 1. Conditions: several offences in concurrence, and an educational measure is imposed. Content: one measure, or the pair of čl. 40 st. 1
(supervision with special obligations, and nothing else). -/
def oneMeasure : Norm Case Imposed :=
  { source := source "čl. 48 st. 1"
    scope := fun s => 2 ≤ s.offences ∧ s.educationalMeasure = true
    deontic := .duty fun _ c =>
      c.count = 1 ∨ (c.supervision = true ∧ c.specialObligations = true ∧ c.centre = false ∧ c.others = 0) }

/-- Two offences in concurrence, referral to the centre, parents who neglected supervision but can give it. -/
def witness : Case := ⟨2, true, true, true⟩

def both : Imposed := ⟨true, true, false, 0⟩

theorem unsettled :
    ¬ Settled supervisionBesideCentre oneMeasure ∧ ¬ Settled oneMeasure supervisionBesideCentre :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨1, true, true, true⟩) (by simp [supervisionBesideCentre]) (by simp [oneMeasure]))
    (not_moreSpecific_of (t := ⟨2, true, false, false⟩) (by simp [oneMeasure]) (by simp [supervisionBesideCentre]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The conflict.** A juvenile committed two offences in concurrence and the court refers them to an educational centre; the parents neglected supervision and are
able to give it. Čl. 36 st. 5 lets the court add intensified supervision by the parents; čl. 48 st. 1 allows only one educational measure. -/
theorem conflict : GenuineConflict supervisionBesideCentre oneMeasure :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [supervisionBesideCentre, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [oneMeasure, witness]),
      both, by simp [both], by simp [both, Imposed.count]⟩,
    unsettled⟩

/-- Control: čl. 48 st. 1 read as a limit on čl. 36 st. 5, which then speaks of one offence only. -/
def supervisionLimited : Norm Case Imposed :=
  { supervisionBesideCentre with
    exceptions := [{ source := source "čl. 48 st. 1", holds := fun s => 2 ≤ s.offences }] }

theorem no_conflict_if_limit : ¬ GenuineConflict supervisionLimited oneMeasure := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  exact ha.2 _ (List.mem_singleton.2 rfl) hb.1.1

end BihLaw.Findings.Bih3672CrossCheck
