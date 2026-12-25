import BihLaw.Defeasible

/-!
# BIH-2158: the educational centre with supervision, for offences in concurrence (FBiH law on children and juveniles in criminal proceedings čl. 36 st. 6 against čl. 48 st. 1)

Formalized in MH-1606. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (7/14, 74/20):
* čl. 32 st. 1: the educational measures are a) 'sudski ukor, posebne obaveze i upućivanje u odgojni centar', b) three measures 'pojačanog nadzora',
  c) three 'zavodske mjere'. So the centre and a supervision are two measures.
* čl. 36 st. 6: 'Uz odluku o upućivanju u odgojni centar sud može izreći i neku od mjera pojačanog nadzora.'
* čl. 48 st. 1: 'Ako je maloljetnik učinio više krivičnih djela u sticaju, a sud odluči da izrekne odgojnu mjeru, cijenit će jedinstveno sva djela i
  izreći samo jednu odgojnu mjeru, osim u slučaju predviđenom u članu 40. stav (1) ovog zakona.'
* čl. 40 st. 1: with a supervision of čl. 37, 38 or 39 the court may set 'jednu ili više posebnih obaveza iz člana 35.'

**Reading.** 'Samo jednu odgojnu mjeru' is one measure of the list of čl. 32 st. 1. Read as only forbidding a separate measure for each offence, with
what the law lets the court add counted in, čl. 48 st. 1 would allow the combination and nothing would collide; but it then had no need to except
čl. 40 st. 1, a combination of the same kind.
-/

namespace BihLaw.Findings.Bih2158

open BihLaw

/-- The court's case against a juvenile. -/
structure Case where
  /-- offences tried together, in concurrence ('u sticaju') when more than one -/
  offences : Nat
  /-- the court has decided on an educational measure -/
  measureDecided : Bool
  /-- the court has decided to send the juvenile to an educational centre -/
  centreDecided : Bool

/-- The educational measures imposed (čl. 32 st. 1). -/
structure Decision where
  /-- 'upućivanje u odgojni centar' -/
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

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- Čl. 36 st. 6 (quoted above). Condition: the court sends the juvenile to a centre, which is an educational measure. It may impose one of the
supervision measures with it. -/
def centreWithSupervision : Norm Case Decision :=
  { source := src "čl. 36 st. 6"
    scope := fun s => 1 ≤ s.offences ∧ s.measureDecided = true ∧ s.centreDecided = true
    deontic := .permission fun _ c =>
      c.centre = true ∧ c.supervision = true ∧ c.obligations = false ∧ c.others = 0 }

/-- Čl. 48 st. 1 (quoted above). Conditions: several offences in concurrence; the court decides on an educational measure. One measure only; its
exception, the case of čl. 40 st. 1, is about what is imposed, a supervision with special obligations and nothing else, so it stands in the content. -/
def oneMeasure : Norm Case Decision :=
  { source := src "čl. 48 st. 1"
    scope := fun s => 2 ≤ s.offences ∧ s.measureDecided = true
    deontic := .duty fun _ c =>
      c.count = 1 ∨ (c.supervision = true ∧ c.obligations = true ∧ c.centre = false ∧ c.others = 0) }

/-- Two offences in concurrence; the court sends the juvenile to a centre. -/
def witness : Case := ⟨2, true, true⟩

/-- The centre and, with it, a measure of supervision. -/
def both : Decision := ⟨true, true, false, 0⟩

/-- The witness is a juvenile tried for two thefts in concurrence whom the court sends to a centre, adding supervision by the parents. Čl. 36 st. 6 allows
it; čl. 48 st. 1 allows one measure, and its exception is another combination. One act; čl. 36 st. 6 also covers a single offence, čl. 48 st. 1 also every
other measure, so neither is the special one. -/
theorem conflict : GenuineConflict centreWithSupervision oneMeasure := by
  refine ⟨witness, ⟨⟨?_, by intro e he; cases he⟩, ⟨?_, by intro e he; cases he⟩, ?_⟩, ?_⟩
  · exact ⟨by decide, rfl, rfl⟩
  · exact ⟨by decide, rfl⟩
  · refine ⟨both, ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
    intro h
    rcases h with h | h
    · exact absurd h (by decide)
    · exact Bool.false_ne_true h.2.1
  · refine unsettled_within_act_of_incomparable (a := centreWithSupervision) (b := oneMeasure) rfl ?_ ?_ ?_ ?_ ?_ ?_
    · exact not_moreSpecific_of (t := ⟨1, true, true⟩) ⟨by decide, rfl, rfl⟩
        (fun h => absurd h.1 (by decide))
    · exact not_moreSpecific_of (t := ⟨2, true, false⟩) ⟨by decide, rfl⟩
        (fun h => Bool.false_ne_true h.2.2)
    all_goals exact fun _ h => h

end BihLaw.Findings.Bih2158
