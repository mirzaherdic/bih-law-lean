import BihLaw.Defeasible

/-!
# BIH-3673: the educational centre with supervision, for offences in concurrence (RS law on children and juveniles in criminal proceedings čl. 36 st. 5 against čl. 48 st. 1)

Formalized in MH-2652. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (Službeni glasnik Republike Srpske 13/10, 61/13, 68/20):
* čl. 32 st. 1: the educational measures are а) 'судски укор, посебне обавезе и упућивање у васпитни центар', б) three measures of intensified
  supervision ('појачаног надзора'), в) three institutional ones ('заводске мјере'). So the centre and a supervision are two measures.
* čl. 36 st. 5: 'Уз одлуку о упућивању у васпитни центар суд може изрећи и неку од мјера појачаног надзора.'
* čl. 48 st. 1: 'Ако је малољетник учинио више кривичних дјела у стицају, а суд одлучи да изрекне васпитну мјеру, цијени јединствено сва дјела и
  изриче само једну васпитну мјеру, осим у случају предвиђеном у члану 40. став 1. овог закона.'
* čl. 40 st. 1: with a supervision of čl. 37, 38 or 39 the court may set 'једну или више посебних обавеза из члана 35.'
* čl. 69 st. 1: an adult tried for an offence committed as an older juvenile may be given 'посебна обавеза, мјера појачаног надзора надлежног органа
  старатељства и заводска мјера упућивања у васпитно-поправни дом': the centre is not among them. An `Exception` of čl. 36 st. 5; the witness is still
  a juvenile at the trial.

**Reading.** One educational measure in čl. 48 st. 1 is one measure of the list of čl. 32 st. 1. Read as only forbidding a separate measure for each
offence, with what the law lets the court add counted in, čl. 48 st. 1 would allow the combination and nothing would collide
(`no_conflict_if_additions_counted_in`); but it then had no need to except čl. 40 st. 1, a combination of the same kind.
-/

namespace BihLaw.Findings.Bih3673

open BihLaw

/-- The court's case against a person for what they did as a juvenile. -/
structure Case where
  /-- offences tried together, in concurrence ('у стицају') when more than one -/
  offences : Nat
  /-- 16 or 17 at the time of the offence -/
  olderJuvenile : Bool
  /-- 18 or older at the trial -/
  adultAtTrial : Bool
  /-- the court has decided on an educational measure -/
  measureDecided : Bool
  /-- the court has decided to send the juvenile to an educational centre -/
  centreDecided : Bool

/-- The educational measures imposed (čl. 32 st. 1). -/
structure Decision where
  /-- 'упућивање у васпитни центар' -/
  centre : Bool
  /-- one of the three measures of intensified supervision -/
  supervision : Bool
  /-- 'посебне обавезе' (one or more: one measure) -/
  obligations : Bool
  /-- the number of other measures: the reprimand and the institutional ones -/
  others : Nat

/-- How many educational measures the decision imposes. -/
def Decision.count (c : Decision) : Nat :=
  c.centre.toNat + c.supervision.toNat + c.obligations.toNat + c.others

/-- The centre and one supervision, nothing else. -/
def Decision.CentreAndSupervision (c : Decision) : Prop :=
  c.centre = true ∧ c.supervision = true ∧ c.obligations = false ∧ c.others = 0

/-- The case of čl. 40 st. 1: a supervision with special obligations, nothing else. -/
def Decision.SupervisionAndObligations (c : Decision) : Prop :=
  c.supervision = true ∧ c.obligations = true ∧ c.centre = false ∧ c.others = 0

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

/-- Čl. 36 st. 5 (quoted above). Condition: the court sends the juvenile to a centre, which is an educational measure. It may impose one of the
supervision measures with it. Exception: čl. 69 st. 1. -/
def centreWithSupervision : Norm Case Decision :=
  { source := src "čl. 36 st. 5"
    scope := fun s => 1 ≤ s.offences ∧ s.measureDecided = true ∧ s.centreDecided = true
    exceptions := [⟨src "čl. 69 st. 1", fun s => s.olderJuvenile = true ∧ s.adultAtTrial = true⟩]
    deontic := .permission fun _ c => c.CentreAndSupervision }

/-- Čl. 48 st. 1 (quoted above). Conditions: several offences in concurrence; the court decides on an educational measure. One measure only; its
exception, the case of čl. 40 st. 1, is about what is imposed, so it stands in the content. -/
def oneMeasure : Norm Case Decision :=
  { source := src "čl. 48 st. 1"
    scope := fun s => 2 ≤ s.offences ∧ s.measureDecided = true
    deontic := .duty fun _ c => c.count = 1 ∨ c.SupervisionAndObligations }

/-- Two offences in concurrence by a juvenile of 16 or 17, still under 18 at the trial; the court sends the juvenile to a centre. -/
def witness : Case := ⟨2, true, false, true, true⟩

/-- The centre and, with it, a measure of supervision. -/
def both : Decision := ⟨true, true, false, 0⟩

/-- The witness is a juvenile tried for two thefts in concurrence whom the court sends to a centre, adding supervision by the parents. Čl. 36 st. 5 allows
it; čl. 48 st. 1 allows one measure, and its exception is another combination. One act; čl. 36 st. 5 also covers a single offence, čl. 48 st. 1 also every
other measure, so neither is the special one. -/
theorem conflict : GenuineConflict centreWithSupervision oneMeasure := by
  refine ⟨witness, ⟨⟨⟨by decide, rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
      both, ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [centreWithSupervision, witness]
  · intro h
    rcases h with h | h
    · exact absurd h (by decide)
    · exact Bool.false_ne_true h.2.1
  · exact not_moreSpecific_of (t := ⟨1, true, false, true, true⟩) ⟨by decide, rfl, rfl⟩
      (fun h => absurd h.1 (by decide))
  · exact not_moreSpecific_of (t := ⟨2, true, false, true, false⟩) ⟨by decide, rfl⟩
      (fun h => Bool.false_ne_true h.2.2)

/-- The reading not taken: one measure for all the offences together, with what čl. 36 st. 5 lets the court add counted in. Then nothing collides. -/
theorem no_conflict_if_additions_counted_in :
    ¬ GenuineConflict centreWithSupervision
      { oneMeasure with
        deontic := .duty fun _ c => c.count = 1 ∨ c.SupervisionAndObligations ∨ c.CentreAndSupervision } := by
  intro ⟨_, ⟨_, _, _, hp, hn⟩, _⟩
  exact hn (Or.inr (Or.inr hp))

end BihLaw.Findings.Bih3673
