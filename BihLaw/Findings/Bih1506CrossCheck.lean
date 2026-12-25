import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1506, cross-check (MH-1416)

Second formalization, written without reading `BihLaw.Findings.Bih1506` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1416 and the texts in `corpus/`.

**The texts.**

* Canton, čl. 149 st. 1: "Privremeno oduzeta roba prodaje se nakon konačnosti i izvršnosti prekršajnog naloga ili pravomoćnosti sudske
  odluke kojom je subjekt nadzora … proglašen krivim za počinjeni prekršaj."; st. 2: "O prodaji privremeno oduzete robe županijski
  inspektor donosi rješenje protiv kojeg se može izjaviti žalba."
* FBiH, čl. 131 st. 1: "Privremeno oduzeti predmet prekršaja, koji nije podložan brzom kvarenju i čiji promet nije zabranjen, prodaje
  se nakon pravomoćnosti sudske odluke ili konačnosti i izvršnosti prekršajnog naloga kojima je izrečena zaštitna mjera
  oduzimanja …"; st. 2: "… inspektor donosi rješenje protiv kojeg se ne može izjaviti žalba."

**Does part VII of the FBiH law bind a cantonal inspector?** Read: yes, at least when the inspector oversees federal or BiH
regulations.

* Čl. 1 names two subjects side by side: inspection "iz nadležnosti federalnih organa uprave" and "jedinstveni postupak
  inspekcijskog nadzora u Federaciji BiH". The second would add nothing if part VII were for federal inspectors only.
* Čl. 2 tač. 2 defines 'inspektor' without a level of government. Where the law means only the federal one it says so
  (čl. 136 st. 1, čl. 137 st. 1 'federalnog inspektora').
* Part VII itself reckons with cantonal inspectors: čl. 107 st. 2 "budžeta nivoa vlasti (Federacija, kanton) zavisno od nivoa
  postupajućeg inspektora"; čl. 137 st. 2 and čl. 139 the appeal against their decisions; čl. 147 st. 1 tač. 6 the seal "Federalne
  uprave, odnosno organa nadležnog za obavljanje inspekcijskih poslova".
* Against: čl. 2 tač. 1 defines 'inspekcijski organ' as a federal body. The articles used here speak of the 'inspektor'.

`binds` takes the narrower form (federal or BiH regulations); `conflict_any_regulation` gives the wider one, and
`no_collision_if_federal_only` shows that the finding falls if part VII is for federal inspectors only.

**Readings.** 'Predmet prekršaja' covers goods (FBiH čl. 2 tač. 5 a). Perishable and banned goods have their own articles in both laws
(canton čl. 147, 148; FBiH čl. 127, 130), so both sale articles are read without them. The Federation's extra condition, a protective
measure of confiscation, is kept in its norm. 'Ne može se izjaviti žalba' makes an appeal inadmissible: lodging one is not a lawful
remedy, while the canton's law gives the right to it.
-/

namespace BihLaw.Findings.Bih1506CrossCheck

open BihLaw

/-- Whose inspector carries out the supervision. -/
inductive Level where
  | federal
  | cantonal
  deriving Repr, DecidableEq

/-- Whose regulation the supervision enforces. -/
inductive Regulation where
  | federalOrState
  | cantonal
  deriving Repr, DecidableEq

/-- Part VII binds the inspector: a federal one always, a cantonal one when overseeing federal or BiH regulations. -/
def binds (l : Level) (r : Regulation) : Prop := l = .federal ∨ r = .federalOrState

/-- The wider reading: every inspector in the Federation ('jedinstveni postupak'). -/
def bindsAll (_ : Level) (_ : Regulation) : Prop := True

/-- The reading not taken: federal inspectors only. -/
def bindsFederal (l : Level) (_ : Regulation) : Prop := l = .federal

/-- An inspector's decision to sell seized goods. -/
structure Situation where
  inspector : Level
  regulation : Regulation
  perishable : Bool
  tradeBanned : Bool
  /-- the misdemeanour order is final and enforceable, or the judgment finding guilt is final -/
  guiltFinal : Bool
  /-- that order or judgment imposes the protective measure of confiscation (FBiH čl. 131 st. 1) -/
  confiscationImposed : Bool
  deriving Repr, DecidableEq

/-- What the supervised person may do against the decision. -/
inductive Remedy where
  | appeal
  | noAppeal
  deriving Repr, DecidableEq

/-- Canton čl. 149 st. 1 and 2: an appeal may be lodged. -/
def cantonal : Norm Situation Remedy where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 149 st. 2" }
  enacted := 20090326
  scope s := s.inspector = .cantonal ∧ s.perishable = false ∧ s.tradeBanned = false ∧ s.guiltFinal = true
  deontic := .permission fun _ _ => True

/-- FBiH čl. 131 st. 1 and 2: no appeal may be lodged. `b`: whom part VII binds. -/
def federalFor (b : Level → Regulation → Prop) : Norm Situation Remedy where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 131 st. 2" }
  enacted := 20140911
  scope s := b s.inspector s.regulation ∧ s.perishable = false ∧ s.tradeBanned = false ∧ s.guiltFinal = true ∧
    s.confiscationImposed = true
  deontic := .duty fun _ c => c ≠ .appeal

def federal : Norm Situation Remedy := federalFor binds

/-- A cantonal inspector overseeing a federal law decides to sell durable, lawful goods confiscated by a final order. -/
def witness : Situation := ⟨.cantonal, .federalOrState, false, false, true, true⟩

/-- The appeal the canton's law allows is the one the Federation's law excludes. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl, rfl, rfl⟩, Remedy.appeal, trivial, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The wider reading of part VII: the same under cantonal regulations. -/
theorem conflict_any_regulation : GenuineConflict cantonal (federalFor bindsAll) :=
  ⟨{ witness with regulation := .cantonal },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl, rfl, rfl⟩, Remedy.appeal, trivial, fun h => h rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: were part VII for federal inspectors only, nothing would collide. -/
theorem no_collision_if_federal_only (s : Situation) : ¬ Collide cantonal (federalFor bindsFederal) s := by
  intro ⟨ha, hb, _⟩
  have h1 : s.inspector = .cantonal := ha.1.1
  have h2 : s.inspector = .federal := hb.1.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih1506CrossCheck
