import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0733, cross-check (MH-1122)

Second formalization, written without reading `BihLaw.Findings.Bih0733` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`: OZ = Okvirni zakon o visokom
obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The text.** OZ čl. 34: "Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom, u skladu s kriterijima
određenim zakonom, statutom visokoškolske ustanove i općeprihvaćenim standardima u datoj struci." ZVO čl. 76 st. 6:
"Избор у више звање и реизбор академског особља проводи се објављивањем интерног конкурса на начин утврђен статутом."

**Is an election to a higher title or a re-election an 'izbor'?** Yes: OZ čl. 32 speaks of "izbora u isto ili više
zvanje", čl. 33 of "ponovnog izbora"; and čl. 34 speaks of "svim slučajevima".

**Do the state's words leave room?** "u skladu s kriterijima određenim zakonom, statutom" leaves the criteria to other
acts, not the form of the competition. OZ čl. 63 st. 2 leaves the cantons what the act does not regulate; this it
does. Čl. 63 st. 1 had cantonal laws harmonised within six months. No clause of either act yields.

**Is an internal competition a public one?** ZVO itself opposes them: the public one of čl. 76 st. 1 is published in a
daily paper and on the web page (st. 2), and čl. 86 st. 1 exempts "напредовања или реизбора" from it.
Both articles say how the election is carried out, so one election is made by one kind of call. A
voluntary public call beside an internal one would leave it open which of them the election is made by.
-/

namespace BihLaw.Findings.Bih0733CrossCheck

open BihLaw

/-- Which election of academic staff it is. -/
inductive Izbor where
  /-- first election, with a new employment (ZVO čl. 76 st. 1) -/
  | prvi
  /-- "Избор у више звање" -/
  | viseZvanje
  /-- "реизбор", to the same title -/
  | reizbor
  deriving DecidableEq, Repr

/-- An election to be carried out by a higher education institution. -/
structure Situation where
  izbor : Izbor
  /-- the person elected is, or is to be, academic staff -/
  akademskoOsoblje : Bool
  /-- an institution of Bosansko-podrinjski kanton Goražde -/
  uKantonu : Bool
  /-- OZ čl. 65: "teološke fakultete, visoke teološke škole i akademije" -/
  teoloska : Bool
  deriving DecidableEq, Repr

/-- The call by which the election is made. -/
inductive Conduct where
  /-- "javnim konkursom": open to anyone -/
  | javniKonkurs
  /-- "интерног конкурса": within the institution -/
  | interniKonkurs
  /-- no competition -/
  | bezKonkursa
  deriving DecidableEq, Repr

def oz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- OZ čl. 34 (quoted above). Condition: an election of academic staff, "u svim slučajevima". Exception: OZ čl. 65,
"Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def javno : Norm Situation Conduct :=
  { source := oz "čl. 34"
    enacted := 20070815
    scope := fun s => s.akademskoOsoblje = true
    exceptions := [{ source := oz "čl. 65", holds := fun s => s.teoloska = true }]
    deontic := .duty fun _ c => c = .javniKonkurs }

/-- ZVO čl. 76 st. 6 (quoted above). Conditions: an institution of the canton, academic staff, an election to a higher
title or a re-election. -/
def interno : Norm Situation Conduct :=
  { source := zvo "čl. 76 st. 6"
    enacted := 20260227
    scope := fun s => s.uKantonu = true ∧ s.akademskoOsoblje = true ∧ (s.izbor = .viseZvanje ∨ s.izbor = .reizbor)
    deontic := .duty fun _ c => c = .interniKonkurs }

/-- Every election ZVO čl. 76 st. 6 governs, theological schools aside, collides with OZ čl. 34. -/
theorem collides (s : Situation) (h : interno.scope s) (ht : s.teoloska = false) : Collide javno interno s := by
  refine ⟨⟨h.2.1, ?_⟩, Norm.applies_of_no_exceptions rfl h, ?_⟩
  · intro e he hs
    cases he with
    | head => rw [show s.teoloska = true from hs] at ht; cases ht
    | tail _ h' => cases h'
  · intro c hc
    have h1 : c = .javniKonkurs := hc.1
    have h2 : c = .interniKonkurs := hc.2
    rw [h1] at h2
    cases h2

/-- A docent of a faculty in Goražde to be elected associate professor. -/
def witness : Situation := { izbor := .viseZvanje, akademskoOsoblje := true, uKantonu := true, teoloska := false }

/-- The state law wants the docent's election made by a public competition, the canton's by an internal one. Two legal
orders, neither norm yields: genuine. -/
theorem conflict : GenuineConflict javno interno :=
  ⟨witness, collides witness ⟨rfl, rfl, Or.inl rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a re-election. -/
theorem collides_reizbor : Collide javno interno { witness with izbor := .reizbor } :=
  collides _ ⟨rfl, rfl, Or.inr rfl⟩ rfl

/-- Control: a first election is made by public competition in both acts. -/
theorem no_collide_prvi : ¬ Collide javno interno { witness with izbor := .prvi } := by
  intro h
  rcases h.2.1.1.2.2 with h | h <;> cases h

end BihLaw.Findings.Bih0733CrossCheck
