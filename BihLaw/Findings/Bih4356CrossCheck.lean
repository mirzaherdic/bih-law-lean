import BihLaw.Defeasible

/-!
# BIH-4356, cross-check (MH-3962)

Second formalization, written without reading `BihLaw.Findings.Bih4356` or the finding's explanation (`docs/method/cross-check.md`).
Written from the claim, `corpus/canton-srednjobosanski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-s-djecom/` and
`corpus/fbih/zakon-o-zastiti-civilnih-zrtava-rata/`.

* SBK čl. 106 st. 3: foreign citizens "ostvaruju prava utvrđena ovim zakonom ako po istom osnovu ne ostvaruju prava od države čiji su državljani ili
  države na čijem području imaju prebivalište, u skladu s reciprocitetom". A foreigner has the rights only as far as the own state gives
  such rights to citizens of BiH; where it gives none, there are none.
* 60/23 čl. 12 st. 4: the same sentence without "u skladu s reciprocitetom". The federal law does not speak of reciprocity anywhere.
* Reciprocity is taken as a fact about the other state (no treaty and no law or practice that gives the right to citizens of BiH).
  `no_collision_if_only_manner` is the reading in which the words set no condition.
* The situation is a victim who meets the other conditions of both laws (60 % or more, 60/23 čl. 18; SBK čl. 103), so reciprocity decides.
  The right at stake is the personal disability benefit, which both laws give. Residence is no condition for foreigners; čl. 12 st. 7 names the
  body of the last residence in the Federation, here in the canton.
* One right or two: the canton's chapter III has the federal rights under the same names, protection of civilian victims is a shared competence
  (60/23 čl. 3), the canton may "utvrđuju, osiguravaju i proširuju obim prava utvrđenih ovim zakonom" (čl. 4) and had six months to bring
  its rules into line (čl. 56). So the cantonal rule is read as one on who gets the right in the canton at all. That is an inference, no
  clause says it; `no_collision_if_separate` is the reading of a right of the canton's own beside the federal one.
* Neither law has a clause that gives way to the other; čl. 57 of 60/23 ends only provisions of the federal law 36/99.
* The amending law 2/06 of the canton was not found: the cantonal text is that of 10/05 with the later amendments.
-/

namespace BihLaw.Findings.Bih4356CrossCheck

open BihLaw

/-- A person with damage of the body from a war circumstance, whose last residence in the Federation is in the canton. -/
structure Foreigner where
  /-- a foreign citizen and not one of BiH -/
  foreign : Bool
  /-- a civilian hurt in a circumstance of both laws (60/23 čl. 10 st. 1 tač. a; SBK čl. 103 st. 1) -/
  civilianVictim : Bool
  percent : Nat
  /-- by a leftover of war material, after the war (60/23 čl. 20 st. 2) -/
  leftoverMaterial : Bool
  requestInTime : Bool
  /-- has rights on the same ground from the state of citizenship or of residence -/
  rightsFromOtherState : Bool
  /-- the state of citizenship gives citizens of BiH such rights -/
  reciprocity : Bool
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
    article := "čl. 106 st. 3" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23",
    article := article }

/-- čl. 106 st. 3: without reciprocity a foreign citizen has none of the rights. -/
def cantonDenies : Norm Foreigner Award :=
  { source := cantonSource,
    scope := fun p => p.foreign = true ∧ p.reciprocity = false,
    deontic := .duty fun _ a => a.federal = false ∧ a.cantonal = false }

/-- čl. 12 st. 4: "Strani državljani, koji su tjelesno oštećenje zadobili … kao civilna žrtva rata, ostvaruju prava utvrđena ovim zakonom, ako po istom
osnovu ne ostvaruju prava od države čiji su državljani ili države na čijem teritoriju imaju prebivalište." Čl. 18, 22: the personal disability
benefit from 60 %. Čl. 20: the time limit. -/
def federalGives : Norm Foreigner Award :=
  { source := federalSource "čl. 12 st. 4",
    enacted := 20230817,
    scope := fun p => p.foreign = true ∧ p.civilianVictim = true ∧ 60 ≤ p.percent ∧ p.rightsFromOtherState = false ∧
      (p.requestInTime = true ∨ p.leftoverMaterial = true),
    exceptions := [ /- čl. 6 st. 1: "… ne može ostvarivati osoba koja isto pravo koristi ili može koristiti po osnovu drugih propisa." -/
      { source := federalSource "čl. 6 st. 1", holds := fun p => p.sameRightElsewhere = true },
      { source := federalSource "čl. 13 st. 1, 4", holds := fun p => p.convictedOrAccused = true },
      { source := federalSource "čl. 14 st. 1", holds := fun p => p.serving = true } ],
    deontic := .permission fun _ a => a.federal = true ∧ a.cantonal = false }

/-- A foreign citizen who lived in the canton and lost a leg to a mine after the war: 80 %. Neither the own state nor another pays anything
for it, and the own state gives citizens of BiH no such right. -/
def witness : Foreigner := ⟨true, true, 80, true, false, false, false, false, false, false⟩

theorem canton_applies : cantonDenies.applies witness := by
  exact Norm.applies_of_no_exceptions rfl (by simp [cantonDenies, witness])

theorem federal_applies : federalGives.applies witness := by
  refine ⟨by simp [federalGives, witness], ?_⟩
  intro e he
  simp only [federalGives, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [witness]

/-- A foreign citizen hurt by a mine, with nothing from the own state, which gives citizens of BiH no such right either. The federal law gives
the benefit, the cantonal law not. -/
theorem conflict : GenuineConflict cantonDenies federalGives :=
  ⟨witness, ⟨canton_applies, federal_applies, ⟨true, false⟩, ⟨rfl, rfl⟩, fun h => nomatch h.1⟩,
    unsettled_of_order_ne (fun h => nomatch h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The cantonal rule if it spoke only of a right of the canton's own, beside the federal one. -/
def cantonDeniesSeparate : Norm Foreigner Award :=
  { cantonDenies with deontic := .duty fun _ a => a.cantonal = false }

/-- Then nothing collides: the federal right is recognised and the cantonal one is not. -/
theorem no_collision_if_separate (p) : ¬ Collide cantonDeniesSeparate federalGives p := by
  intro ⟨_, _, a, ha, hn⟩
  exact hn ha.2

/-- The cantonal rule if "u skladu s reciprocitetom" set no condition: it would deny the right only to those paid by another state. -/
def cantonDeniesManner : Norm Foreigner Award :=
  { cantonDenies with scope := fun p => p.foreign = true ∧ p.rightsFromOtherState = true }

/-- Then the two laws say the same, and nothing collides. -/
theorem no_collision_if_only_manner (p) : ¬ Collide cantonDeniesManner federalGives p := by
  intro hc
  have h1 := hc.1.1.2
  have h2 := hc.2.1.1.2.2.2.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih4356CrossCheck
