import BihLaw.Defeasible

/-!
# BIH-4314, cross-check (MH-3959)

Second formalization, written without reading `BihLaw.Findings.Bih4314` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/`.

KZ = Zakon o zaštiti obitelji s djecom (Županija Posavska, 9/26); FZ = the federal law on support to families with children (52/22, 58/24).

* KZ čl. 32 st. 1 a: "da ima državljanstvo Bosne i Hercegovine"; st. 2: a mother who does not meet st. 1 may have the right if the father
  meets its conditions (citizenship and two years of residence in the canton). Čl. 19 st. 3 admits foreigners for the benefit of
  *employed* mothers; čl. 32 has no such paragraph. Čl. 46 st. 1 b fines a centre that lets a person use a right not theirs.
* FZ čl. 9 st. 2: "Izuzetno od stava (1) …, stranom državljaninu kojemu je odobren stalni boravak na teritoriji Federacije, pripadaju prava iz
  ovog zakona pod uslovima utvrđenim ovim zakonom i ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju između Bosne i
  Hercegovine i zemlje porijekla". St. 3: the foreigner has to prove that no right on the same basis is drawn in the home country.
* Agreement with the Federal Republic of Yugoslavia (MU 16/03) čl. 2 st. 1: it covers the regulations in BiH on "5. novčanoj naknadi u vezi sa
  materinstvom i dodatku na djecu". The benefit of FZ čl. 10 st. 1 b is a money benefit for childbirth and care, so "isto pravo" is regulated. That
  the other side lists only the child allowance under 5 (and "materinstvo" under 1) does not matter: FZ asks for the right here. Čl. 4 st. 1 treats nationals
  of the other state as its own when these regulations are applied, which points the same way.

One benefit, not two (the same 55 %, person, centre and budget; FZ čl. 45): an inference, as in BIH-4313. No clause of either law gives way.
-/

namespace BihLaw.Findings.Bih4314CrossCheck

open BihLaw

/-- An unemployed mother without BiH citizenship who claims the benefit at a centre in the canton. -/
structure Claim where
  bihCitizen : Bool
  /-- "odobren stalni boravak na teritoriji Federacije" -/
  permanentResidence : Bool
  monthsInCanton : Nat
  /-- the same right is regulated by a social insurance agreement of BiH with her country of origin or residence -/
  agreementCoversRight : Bool
  /-- FZ čl. 9 st. 3: shown that she draws no right on the same basis there -/
  noBenefitAbroad : Bool
  unemployed : Bool
  /-- KZ čl. 33, FZ čl. 18 -/
  recordsShowIt : Bool
  /-- a ground of ending of KZ čl. 36 or FZ čl. 21 is present -/
  ended : Bool
  fatherBihCitizen : Bool
  fatherMonthsInCanton : Nat
  /-- KZ čl. 48 -/
  earlierDecision : Bool

/-- KZ čl. 32 st. 1 for the mother, or st. 2 for the father. -/
def Qualifies (c : Claim) : Prop :=
  (c.bihCitizen = true ∧ 24 ≤ c.monthsInCanton) ∨ (c.fatherBihCitizen = true ∧ 24 ≤ c.fatherMonthsInCanton)

def canton (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Posavske 9/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article }

/-- FZ čl. 9 st. 2 and 3, 17 st. 1, 18: the benefit (`true`: granted) belongs to her. -/
def right : Norm Claim Bool :=
  { source := federal "čl. 9 st. 2",
    enacted := 20220709,
    scope := fun c => c.bihCitizen = false ∧ c.permanentResidence = true ∧ c.agreementCoversRight = true ∧ c.noBenefitAbroad = true ∧
      c.unemployed = true ∧ c.recordsShowIt = true ∧ c.ended = false,
    deontic := .permission fun _ granted => granted = true }

/-- KZ čl. 32 st. 1 a and st. 2: the centre may grant it only if the mother, or the father, meets the conditions; čl. 48 is an exception. -/
def limit : Norm Claim Bool :=
  { source := canton "čl. 32 st. 1 tač. a, st. 2",
    enacted := 20260723,
    scope := fun c => c.unemployed = true,
    exceptions := [{ source := canton "čl. 48", holds := fun c => c.earlierDecision = true }],
    deontic := .duty fun c granted => granted = true → Qualifies c }

/-- A national of Serbia with permanent residence has lived in Odžak for five years; the father, a national of Serbia too, lives with her. She
is registered as unemployed and draws nothing in Serbia. Her residence is long enough: only citizenship is missing. -/
def witness : Claim :=
  { bihCitizen := false, permanentResidence := true, monthsInCanton := 60, agreementCoversRight := true, noBenefitAbroad := true,
    unemployed := true, recordsShowIt := true, ended := false, fatherBihCitizen := false, fatherMonthsInCanton := 60,
    earlierDecision := false }

theorem collide : Collide right limit witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩
  · intro e he
    simp [limit] at he
    subst he
    simp [witness]
  · intro h
    have h' := h rfl
    simp [Qualifies, witness] at h'

/-- The right belongs to her under the federal law and the centre may not grant it under the cantonal law; no rule orders the two. -/
theorem conflict : GenuineConflict right limit :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If the father is a citizen with two years of residence nothing collides. -/
theorem no_collision_if_father_qualifies (c : Claim) (h : c.fatherBihCitizen = true ∧ 24 ≤ c.fatherMonthsInCanton) :
    ¬ Collide right limit c := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => Or.inr h

/-- Without an agreement that covers the right the federal law gives nothing either. -/
theorem no_collision_without_agreement (c : Claim) (h : c.agreementCoversRight = false) : ¬ Collide right limit c := by
  intro ⟨⟨hs, _⟩, _⟩
  have := hs.2.2.1
  rw [h] at this
  cases this

/-! ## Added after the comparison

The first module makes the condition on the agreement an open term of the body that decides, where `agreementCoversRight` above is a fact of the
situation. That is the better encoding: the texts name the branch and do not say when it is "isto pravo". The blind theorem is unchanged. -/

/-- FZ čl. 9 st. 2: whether the agreement regulates the same right. -/
def sameRight : OpenTerm Claim :=
  { term := "ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju"
    source := federal "čl. 9 st. 2"
    decidedBy := "the centre for social work, the cantonal ministry on appeal, the court"
    why := "the agreements name 'novčana naknada u vezi sa materinstvom'; the law does not say when that is the same right" }

/-- `right` with the open term in place of the fact. -/
def rightIfDetermined : Norm Claim Bool :=
  { right with
    scope := fun c => c.bihCitizen = false ∧ c.permanentResidence = true ∧ sameRight.Holds c ∧ c.noBenefitAbroad = true ∧
      c.unemployed = true ∧ c.recordsShowIt = true ∧ c.ended = false }

/-- The conflict, if the body determines that the agreement regulates the same right. -/
theorem conflict_if_determined (h : Determined [sameRight] witness) : GenuineConflict rightIfDetermined limit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h sameRight (List.mem_singleton.mpr rfl), rfl, rfl, rfl, rfl⟩, collide.2.1, collide.2.2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4314CrossCheck
