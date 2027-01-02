import BihLaw.Defeasible

/-!
# BIH-4347 (rejected): the notice on priority without waiting, Hercegovačko-neretvanski kanton

* Hercegovačko-neretvanski kanton, Zakon o dopunskim pravima branilaca i članova njihovih porodica (Z; 6/18 to 11/23), čl. 36: the canton's competent body and the municipalities 'osigurati će isticanje
  obavještenja na vidnim mjestima (…) da prednost bez čekanja u redu imaju teži ratni vojni invalidi i roditelji šehida/ poginulih branilaca'.
* FBiH Zakon o pravima branilaca i članova njihovih porodica (VL; 33/04 to 6/26), čl. 27 st. 5: 'Nadležni organi osigurat će isticanje obavijesti na vidnim mjestima (…) da prednost bez čekanja u redu imaju
  ratni vojni invalidi i porodice šehida i poginulih branilaca'.

**Why nothing collides.** Each law says what the notice must tell. The heavier invalids are war invalids, and the parents belong to the family (VL čl. 17 st. 1 tač. 3), so a notice with the federal wording also
tells that the persons of Z čl. 36 have priority. Z has no 'samo' and does not say that the others wait; its čl. 2 calls its rights a 'dopuna i nadogradnja osnovnih prava', which speaks against reading it
as taking a federal right away. This is an inference: no clause says that the cantonal list is open.

**The reading not taken.** If the notice had to name the persons of Z čl. 36 and nobody else, the two would collide (`conflict_if_exhaustive`).
-/

namespace BihLaw.Findings.Bih4347

open BihLaw

/-- A place where the notice is put up. -/
structure Place where
  /-- a hospital, court, office or other public institution in the canton -/
  publicInstitution : Bool

/-- Whom the notice tells to have priority without waiting. -/
structure Notice where
  heavierInvalids : Bool
  otherInvalids : Bool
  parents : Bool
  otherFamily : Bool

/-- Z čl. 36 (quoted above): the notice says that the heavier invalids and the parents have priority. -/
def cantonal : Norm Place Notice :=
  { source := { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
                act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu"
                gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article := "čl. 36" }
    scope := fun p => p.publicInstitution = true
    deontic := .duty fun _ n => n.heavierInvalids = true ∧ n.parents = true }

/-- VL čl. 27 st. 5 (quoted above): the notice says that all war invalids and the families have priority. -/
def federal : Norm Place Notice :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
                gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 27 st. 5" }
    scope := fun p => p.publicInstitution = true
    deontic := .duty fun _ n => n.heavierInvalids = true ∧ n.otherInvalids = true ∧ n.parents = true ∧ n.otherFamily = true }

/-- Whatever keeps the federal duty keeps the cantonal one. -/
theorem federal_notice_meets_both (n : Notice)
    (h : n.heavierInvalids = true ∧ n.otherInvalids = true ∧ n.parents = true ∧ n.otherFamily = true) :
    n.heavierInvalids = true ∧ n.parents = true := ⟨h.1, h.2.2.1⟩

/-- One notice, with the federal wording, honours both. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨_, h⟩ => h.1.2.2 ⟨true, true, true, true⟩ ⟨⟨rfl, rfl⟩, rfl, rfl, rfl, rfl⟩

/-- Z čl. 36 if the notice may name nobody else. -/
def cantonalExhaustive : Norm Place Notice :=
  { cantonal with deontic := .duty fun _ n =>
      n.heavierInvalids = true ∧ n.parents = true ∧ n.otherInvalids = false ∧ n.otherFamily = false }

/-- Control: on that reading no notice honours both. -/
theorem conflict_if_exhaustive : GenuineConflict cantonalExhaustive federal := by
  refine ⟨⟨true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro n ⟨hc, hf⟩
  have a : n.otherInvalids = false := hc.2.2.1
  have b : n.otherInvalids = true := hf.2.1
  rw [a] at b
  cases b

end BihLaw.Findings.Bih4347
