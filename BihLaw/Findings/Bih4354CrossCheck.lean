import BihLaw.Defeasible

/-!
# BIH-4354, cross-check (MH-3962)

Second formalization, written without reading `BihLaw.Findings.Bih4354` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-srednjobosanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-s-djecom/` and
`corpus/fbih/zakon-o-zastiti-civilnih-zrtava-rata/`.

* SBK čl. 112 st. 1 tač. 1: "udovica kad navrši 55 godina života ili udovac kad navrši 65 godina života, a i prije navršenih 55 godina, odnosno 65
  godina života ako su nesposobni za privređivanje". Exceptions: st. 3 (spouse sharing the benefit with a child), st. 4 (spouse of an
  invalid who drew the care allowance until death).
* 60/23 čl. 34 tač. a: the same words with 50 and 60; tač. c the same rule on sharing with a child. Čl. 31 and 33 tač. a: spouse of a
  civilian killed or missing in the circumstances of čl. 10 st. 1 tač. a. Čl. 20 (time limit) speaks only of damage of the body.
* One right or two: the canton's chapter III has the federal rights under the same names, protection of civilian victims is a shared competence
  (60/23 čl. 3), the canton may "utvrđuju, osiguravaju i proširuju obim prava utvrđenih ovim zakonom" (čl. 4) and had six months to bring
  its rules into line (čl. 56). So the cantonal rule is read as one on who gets the right in the canton at all. That is an inference, no
  clause says it; `no_collision_if_separate` is the reading of a right of the canton's own beside the federal one.
* Neither law has a clause that gives way to the other; čl. 57 of 60/23 ends only provisions of the federal law 36/99.
* The amending law 2/06 of the canton was not found: the cantonal text is that of 10/05 with the later amendments.
-/

namespace BihLaw.Findings.Bih4354CrossCheck

open BihLaw

/-- The surviving spouse of a civilian victim of war, resident in the canton. -/
structure Spouse where
  /-- a widow; otherwise a widower -/
  widow : Bool
  age : Nat
  unableToEarn : Bool
  /-- the spouse was a civilian, killed or missing in the circumstances of čl. 10 st. 1 tač. a -/
  killedCivilian : Bool
  /-- a child of the family has the benefit (SBK čl. 112 st. 3; 60/23 čl. 34 tač. c) -/
  childEntitled : Bool
  /-- all conditions of SBK čl. 112 st. 4 are met (care allowance until death, five years together, no work, no pension) -/
  careAllowanceCase : Bool
  citizenBiH : Bool
  residenceMonths : Nat
  sameRightElsewhere : Bool
  /-- convicted of an offence of 60/23 čl. 13 st. 1, or such proceedings are pending (st. 4) -/
  convictedOrAccused : Bool
  /-- serving a prison sentence of six months or more (60/23 čl. 14 st. 1) -/
  serving : Bool

/-- What the authority recognises: the right under the federal law, and a right under the cantonal law. -/
structure Award where
  federal : Bool
  cantonal : Bool

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom",
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26",
    article := "čl. 112 st. 1 tač. 1" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23",
    article := article }

/-- čl. 112 st. 1 tač. 1 with st. 3 and 4: below 55 (widow) or 65 (widower), and able to earn, a spouse has no right. -/
def cantonDenies : Norm Spouse Award :=
  { source := cantonSource,
    scope := fun p => p.age < (if p.widow then 55 else 65) ∧ p.unableToEarn = false,
    exceptions := [
      /- "bračni drug ima pravo na porodičnu invalidninu kao sauživalac s njima, bez obzira na uvjete iz stava 1. tačke 1." -/
      { source := { cantonSource with article := "čl. 112 st. 3" }, holds := fun p => p.childEntitled = true },
      /- "Izuzetno od odredaba stava 1. tačke 1. …" -/
      { source := { cantonSource with article := "čl. 112 st. 4" }, holds := fun p => p.careAllowanceCase = true } ],
    deontic := .duty fun _ a => a.federal = false ∧ a.cantonal = false }

/-- čl. 34 tač. a with čl. 31, 33 tač. a and 12: "udovica - kad navrši 50 godina života ili udovac - kad navrši 60 godina života, a i prije navršenih 50
godina, odnosno 60 godina života, ako su nesposobni za privređivanje". -/
def federalGives : Norm Spouse Award :=
  { source := federalSource "čl. 34 tač. a",
    enacted := 20230817,
    scope := fun p => p.killedCivilian = true ∧ ((if p.widow then 50 else 60) ≤ p.age ∨ p.unableToEarn = true) ∧
      p.citizenBiH = true ∧ 6 ≤ p.residenceMonths,
    exceptions := [ /- čl. 6 st. 1: "… ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa." -/
      { source := federalSource "čl. 6 st. 1", holds := fun p => p.sameRightElsewhere = true },
      { source := federalSource "čl. 13 st. 1, 4", holds := fun p => p.convictedOrAccused = true },
      { source := federalSource "čl. 14 st. 1", holds := fun p => p.serving = true } ],
    deontic := .permission fun _ a => a.federal = true ∧ a.cantonal = false }

/-- A widow of 52 whose husband, a civilian, was killed by a mine; she can earn and no child has the benefit. -/
def witness : Spouse := ⟨true, 52, false, true, false, false, true, 120, false, false, false⟩

theorem canton_applies : cantonDenies.applies witness := by
  refine ⟨by simp [cantonDenies, witness], ?_⟩
  intro e he
  simp only [cantonDenies, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem federal_applies : federalGives.applies witness := by
  refine ⟨by simp [federalGives, witness], ?_⟩
  intro e he
  simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- A widow of 52, able to earn, whose husband was killed as a civilian: the federal law gives her the family benefit from 50, the cantonal
law only from 55. -/
theorem conflict : GenuineConflict cantonDenies federalGives :=
  ⟨witness, ⟨canton_applies, federal_applies, ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The cantonal rule if it spoke only of a right of the canton's own, beside the federal one. -/
def cantonDeniesSeparate : Norm Spouse Award :=
  { cantonDenies with deontic := .duty fun _ a => a.cantonal = false }

/-- Then nothing collides: the federal right is recognised and the cantonal one is not. -/
theorem no_collision_if_separate (p) : ¬ Collide cantonDeniesSeparate federalGives p := by
  intro ⟨_, _, a, ha, hn⟩
  exact hn ha.2

/-- The widower of 62, in the same position. -/
def widower : Spouse := { witness with widow := false, age := 62 }

theorem widower_collides : Collide cantonDenies federalGives widower := by
  refine ⟨⟨by simp [cantonDenies, widower, witness], ?_⟩, ⟨by simp [federalGives, widower, witness], ?_⟩,
    ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩
  · intro e he
    simp only [cantonDenies, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [widower, witness]
  · intro e he
    simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl <;> simp [widower, witness]

/-- A spouse unable to earn has the right under both laws. -/
theorem no_collision_if_unable (p : Spouse) (h : p.unableToEarn = true) : ¬ Collide cantonDenies federalGives p := by
  intro hc
  have := hc.1.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih4354CrossCheck
