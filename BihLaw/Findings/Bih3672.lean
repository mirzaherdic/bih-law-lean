import BihLaw.Defeasible

/-!
# BIH-3672: the educational centre with supervision, for offences in concurrence (Brčko law on children and juveniles in criminal proceedings čl. 36 st. 5 against čl. 48 st. 1)

Formalized in MH-2656. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 44/11):
* čl. 32 st. 1: the educational measures are a) 'sudski ukor, posebne obaveze i upućivanje u vaspitni centar', b) three measures of intensified
  supervision ('pojačanog nadzora'), c) three institutional ones ('zavodske mjere'). So the centre and a supervision are two measures.
* čl. 36 st. 5: 'Uz odluku o upućivanju u vaspitni centar sud može izreći i neku od mjera pojačanog nadzora.'
* čl. 48 st. 1: 'Ako je maloljetnik učinio više krivičnih djela u sticaju, a sud odluči da izrekne vaspitnu mjeru, cijeni jedinstveno sva djela i
  izriče samo jednu vaspitnu mjeru, osim u slučaju predviđenom u članu 40 stavu 1 ovog zakona.'
* čl. 40 st. 1: with a supervision of čl. 37, 38 or 39 the court may set 'jednu ili više posebnih obaveza iz člana 35'.
* čl. 69 st. 1: an adult tried for an offence committed as a juvenile may be given 'posebna obaveza, mjera pojačanog nadzora nadležnog organa
  starateljstva i zavodska mjera upućivanja u vaspitno-popravni dom': the centre is not among them. An `Exception` of čl. 36 st. 5; the witness is
  still a juvenile at the trial. (The RS law has 'stariji maloljetnik' here, this law every juvenile.)

**Reading.** One educational measure in čl. 48 st. 1 is one measure of the list of čl. 32 st. 1. Read as only forbidding a separate measure for each
offence, with what the law lets the court add counted in, čl. 48 st. 1 would allow the combination and nothing would collide
(`no_conflict_if_additions_counted_in`); but it then had no need to except čl. 40 st. 1, a combination of the same kind.
-/

namespace BihLaw.Findings.Bih3672

open BihLaw

/-- The court's case against a person for what they did as a juvenile. -/
structure Case where
  /-- offences tried together, in concurrence ('u sticaju') when more than one -/
  offences : Nat
  /-- 18 or older at the trial -/
  adultAtTrial : Bool
  /-- the court has decided on an educational measure -/
  measureDecided : Bool
  /-- the court has decided to send the juvenile to an educational centre -/
  centreDecided : Bool

/-- The educational measures imposed (čl. 32 st. 1). -/
structure Decision where
  /-- 'upućivanje u vaspitni centar' -/
  centre : Bool
  /-- one of the three measures of intensified supervision -/
  supervision : Bool
  /-- 'posebne obaveze' (one or more: one measure) -/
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
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- Čl. 36 st. 5 (quoted above). Condition: the court sends the juvenile to a centre, which is an educational measure. It may impose one of the
supervision measures with it. Exception: čl. 69 st. 1. -/
def centreWithSupervision : Norm Case Decision :=
  { source := src "čl. 36 st. 5"
    scope := fun s => 1 ≤ s.offences ∧ s.measureDecided = true ∧ s.centreDecided = true
    exceptions := [⟨src "čl. 69 st. 1", fun s => s.adultAtTrial = true⟩]
    deontic := .permission fun _ c => c.CentreAndSupervision }

/-- Čl. 48 st. 1 (quoted above). Conditions: several offences in concurrence; the court decides on an educational measure. One measure only; its
exception, the case of čl. 40 st. 1, is about what is imposed, so it stands in the content. -/
def oneMeasure : Norm Case Decision :=
  { source := src "čl. 48 st. 1"
    scope := fun s => 2 ≤ s.offences ∧ s.measureDecided = true
    deontic := .duty fun _ c => c.count = 1 ∨ c.SupervisionAndObligations }

/-- Two offences in concurrence by a juvenile, still under 18 at the trial; the court sends the juvenile to a centre. -/
def witness : Case := ⟨2, false, true, true⟩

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
  · exact not_moreSpecific_of (t := ⟨1, false, true, true⟩) ⟨by decide, rfl, rfl⟩
      (fun h => absurd h.1 (by decide))
  · exact not_moreSpecific_of (t := ⟨2, false, true, false⟩) ⟨by decide, rfl⟩
      (fun h => Bool.false_ne_true h.2.2)

/-- The reading not taken: one measure for all the offences together, with what čl. 36 st. 5 lets the court add counted in. Then nothing collides. -/
theorem no_conflict_if_additions_counted_in :
    ¬ GenuineConflict centreWithSupervision
      { oneMeasure with
        deontic := .duty fun _ c => c.count = 1 ∨ c.SupervisionAndObligations ∨ c.CentreAndSupervision } := by
  intro ⟨_, ⟨_, _, _, hp, hn⟩, _⟩
  exact hn (Or.inr (Or.inr hp))

end BihLaw.Findings.Bih3672
