import BihLaw.Defeasible

/-!
# BIH-4355, cross-check (MH-3962)

Second formalization, written without reading `BihLaw.Findings.Bih4355` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-srednjobosanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-s-djecom/` and
`corpus/fbih/zakon-o-zastiti-civilnih-zrtava-rata/`.

* SBK čl. 113 st. 2: "Očuh, maćeha i usvojitelj koji su izdržavali lice od kojeg izvode pravo ili ih je to lice izdržavalo najmanje pet godina prije
  smrti, imaju pravo na porodičnu invalidninu …". The five years may belong to both halves or only to the second. `cantonDenies` takes them
  for both; `conflict_other_reading` proves the same where any support by the stepparent is enough. In the witness neither
  supported the other, so nothing turns on it.
* 60/23 čl. 34 tač. g: "očuh i maćeha, koji su sa civilnom žrtvom rata živjeli u zajedničkom domaćinstvu najmanje tri godine prije njene smrti ili
  nestanka, imaju pravo na porodičnu invalidninu, ukoliko nema osoba iz tačke f) ovog člana" (parents and adopters). It asks for no support.
* A shared household is not support: each may live on their own income.
* One right or two: the canton's chapter III has the federal rights under the same names, protection of civilian victims is a shared competence
  (60/23 čl. 3), the canton may "utvrđuju, osiguravaju i proširuju obim prava utvrđenih ovim zakonom" (čl. 4) and had six months to bring
  its rules into line (čl. 56). So the cantonal rule is read as one on who gets the right in the canton at all. That is an inference, no
  clause says it; `no_collision_if_separate` is the reading of a right of the canton's own beside the federal one.
* Neither law has a clause that gives way to the other; čl. 57 of 60/23 ends only provisions of the federal law 36/99.
* The amending law 2/06 of the canton was not found: the cantonal text is that of 10/05 with the later amendments.
-/

namespace BihLaw.Findings.Bih4355CrossCheck

open BihLaw

/-- A stepfather or stepmother of a person killed in the war circumstances, resident in the canton. -/
structure Stepparent where
  /-- the stepchild was a civilian, killed or missing in the circumstances of čl. 10 st. 1 tač. a -/
  killedCivilian : Bool
  /-- years in one household before the death or disappearance -/
  householdYears : Nat
  /-- years before the death in which the stepparent supported the stepchild -/
  supportedYears : Nat
  /-- years before the death in which the stepchild supported the stepparent -/
  wasSupportedYears : Nat
  /-- there is a parent or an adopter (60/23 čl. 34 tač. f) -/
  parentOrAdopter : Bool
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
    article := "čl. 113 st. 2" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23",
    article := article }

/-- čl. 113 st. 2: without five years of support in one direction or the other a stepparent has no right. -/
def cantonDenies : Norm Stepparent Award :=
  { source := cantonSource,
    scope := fun p => p.supportedYears < 5 ∧ p.wasSupportedYears < 5,
    deontic := .duty fun _ a => a.federal = false ∧ a.cantonal = false }

/-- čl. 34 tač. g with čl. 31, 33 tač. d and 12. -/
def federalGives : Norm Stepparent Award :=
  { source := federalSource "čl. 34 tač. g",
    enacted := 20230817,
    scope := fun p => p.killedCivilian = true ∧ 3 ≤ p.householdYears ∧ p.parentOrAdopter = false ∧
      p.citizenBiH = true ∧ 6 ≤ p.residenceMonths,
    exceptions := [ /- čl. 6 st. 1: "… ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa." -/
      { source := federalSource "čl. 6 st. 1", holds := fun p => p.sameRightElsewhere = true },
      { source := federalSource "čl. 13 st. 1, 4", holds := fun p => p.convictedOrAccused = true },
      { source := federalSource "čl. 14 st. 1", holds := fun p => p.serving = true } ],
    deontic := .permission fun _ a => a.federal = true ∧ a.cantonal = false }

/-- A stepmother who lived with the stepchild, a civilian killed by a mine, for three years; each had an income of their own; no parent
or adopter is alive. -/
def witness : Stepparent := ⟨true, 3, 0, 0, false, true, 120, false, false, false⟩

theorem canton_applies : cantonDenies.applies witness := by
  exact Norm.applies_of_no_exceptions rfl (by simp [cantonDenies, witness])

theorem federal_applies : federalGives.applies witness := by
  refine ⟨by simp [federalGives, witness], ?_⟩
  intro e he
  simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- A stepmother shared a household with the killed civilian for three years and neither supported the other; there is no parent. The federal
law gives her the family benefit, the cantonal law does not. -/
theorem conflict : GenuineConflict cantonDenies federalGives :=
  ⟨witness, ⟨canton_applies, federal_applies, ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The cantonal rule if it spoke only of a right of the canton's own, beside the federal one. -/
def cantonDeniesSeparate : Norm Stepparent Award :=
  { cantonDenies with deontic := .duty fun _ a => a.cantonal = false }

/-- Then nothing collides: the federal right is recognised and the cantonal one is not. -/
theorem no_collision_if_separate (p) : ¬ Collide cantonDeniesSeparate federalGives p := by
  intro ⟨_, _, a, ha, hn⟩
  exact hn ha.2

/-- The cantonal rule if the five years belong only to support by the stepchild: any support by the stepparent gives the right. -/
def cantonDeniesOther : Norm Stepparent Award :=
  { cantonDenies with scope := fun p => p.supportedYears = 0 ∧ p.wasSupportedYears < 5 }

/-- The conflict stands on that reading too. -/
theorem conflict_other_reading : GenuineConflict cantonDeniesOther federalGives :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [cantonDeniesOther, witness]), federal_applies,
    ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-- With a parent or an adopter the federal law gives the stepparent nothing under tač. g, and nothing collides. -/
theorem no_collision_with_parent (p : Stepparent) (h : p.parentOrAdopter = true) : ¬ Collide cantonDenies federalGives p := by
  intro hc
  have := hc.2.1.1.2.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih4355CrossCheck
