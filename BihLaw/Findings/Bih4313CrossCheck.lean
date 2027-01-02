import BihLaw.Defeasible

/-!
# BIH-4313, cross-check (MH-3959)

Second formalization, written without reading `BihLaw.Findings.Bih4313` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the articles in `corpus/`.

KZ = Zakon o zaštiti obitelji s djecom (Županija Posavska, 9/26); FZ = the federal law on support to families with children (52/22, 58/24).

* KZ čl. 32 st. 1: "Pravo na porodiljnu naknadu ostvaruje nezaposlena majka s prebivalištem na području Županije, ako ispunjava sljedeće
  uvjete: a) da ima državljanstvo Bosne i Hercegovine, b) da ima neprekidno prebivalište na području Županije najmanje dvije godine prije
  podnošenja zahtjeva". St. 2: a mother who does not meet them may have the right "ukoliko uvjete iz stavka (1) ispunjava otac djeteta".
  Čl. 46 st. 1 b fines a centre that lets a person use a right that does not belong to them, so the list is closed.
* FZ čl. 9 st. 1: the rights are those of "lice koje je državljanin Bosne i Hercegovine i koje ima prebivalište na teritoriji Federacije";
  čl. 17 st. 1: the right of a "porodilja koja nije u radnom odnosu"; čl. 10 st. 2: "pod uslovima, na način i po postupku utvrđenim ovim
  zakonom". No length of residence anywhere in FZ.
* KZ čl. 33 and FZ čl. 18 ask the same three alternatives (register of the unemployed, regular schooling, not employed in the tax records).

**One benefit.** KZ čl. 9 c, 32 to 37 and FZ čl. 10 st. 1 b, 17 to 21 have the same person, the same share (55 % of the lowest pay), the same
grounds of ending, the same centre, and the canton's budget pays (FZ čl. 29 st. 2, KZ čl. 6). FZ čl. 45 orders the cantons to align their
regulations. So KZ regulates the federal benefit and is no "drugo dodatno pravo" of FZ čl. 10 st. 3. This is an inference; the other reading is
`no_collision_if_separate_benefits`.

**No clause gives way.** FZ čl. 22 st. 2 names cantonal regulations for the procedure and the competent body, not for the conditions.
-/

namespace BihLaw.Findings.Bih4313CrossCheck

open BihLaw

/-- A parent, as KZ čl. 32 st. 1 looks at one. -/
structure Parent where
  bihCitizen : Bool
  residentInCanton : Bool
  /-- whole months of unbroken residence in the canton before the claim -/
  monthsInCanton : Nat

/-- An unemployed mother's claim for the benefit at a centre in the canton. -/
structure Claim where
  mother : Parent
  father : Parent
  residentInFederation : Bool
  /-- not in an employment relationship -/
  unemployed : Bool
  /-- KZ čl. 33, FZ čl. 18: registered as unemployed, in regular schooling, or not recorded as employed -/
  recordsShowIt : Bool
  /-- a ground of ending of KZ čl. 36 or FZ čl. 21 is present -/
  ended : Bool
  /-- KZ čl. 48: she already has the right by a decision under the earlier regulations -/
  earlierDecision : Bool

/-- KZ čl. 32 st. 1 a and b. -/
def Meets (p : Parent) : Prop := p.bihCitizen = true ∧ p.residentInCanton = true ∧ 24 ≤ p.monthsInCanton

def canton (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zaštiti obitelji s djecom",
    gazette := "Narodne novine Županije Posavske 9/26", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article }

/-- FZ čl. 9 st. 1, 17 st. 1, 18, 10 st. 2: the benefit (`true`: granted) belongs to her. -/
def right : Norm Claim Bool :=
  { source := federal "čl. 9 st. 1; čl. 17 st. 1",
    enacted := 20220709,
    scope := fun c => c.mother.bihCitizen = true ∧ c.residentInFederation = true ∧ c.unemployed = true ∧ c.recordsShowIt = true ∧
      c.ended = false,
    deontic := .permission fun _ granted => granted = true }

/-- KZ čl. 32 st. 1 and 2: to an unemployed mother the centre may grant it only if she or the father meets both conditions. The
carry-over of earlier decisions (čl. 48) is an exception. -/
def limit : Norm Claim Bool :=
  { source := canton "čl. 32 st. 1 tač. b",
    enacted := 20260723,
    scope := fun c => c.unemployed = true,
    exceptions := [{ source := canton "čl. 48", holds := fun c => c.earlierDecision = true }],
    deontic := .duty fun c granted => granted = true → Meets c.mother ∨ Meets c.father }

/-- A citizen moved with the child's father from Tuzla to Orašje ten months before the claim; both live there and she is registered as unemployed. -/
def witness : Claim :=
  { mother := ⟨true, true, 10⟩, father := ⟨true, true, 10⟩, residentInFederation := true, unemployed := true, recordsShowIt := true,
    ended := false, earlierDecision := false }

theorem collide : Collide right limit witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨rfl, ?_⟩, true, rfl, ?_⟩
  · intro e he
    simp [limit] at he
    subst he
    simp [witness]
  · intro h
    have h' := h rfl
    simp [Meets, witness] at h'

/-- The federal law gives her the benefit, the cantonal law forbids the centre to grant it. Two legal orders, and neither law gives way. -/
theorem conflict : GenuineConflict right limit :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With two years of residence and citizenship of either parent nothing collides. -/
theorem no_collision_if_met (c : Claim) (h : Meets c.mother ∨ Meets c.father) : ¬ Collide right limit c := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

/-- If the cantonal benefit were a separate additional right (FZ čl. 10 st. 3), granting the federal one and refusing the cantonal one would
honour both. The pair is (federal granted, cantonal granted). -/
theorem no_collision_if_separate_benefits (c : Claim) :
    ∃ g : Bool × Bool, g.1 = true ∧ (g.2 = true → Meets c.mother ∨ Meets c.father) :=
  ⟨(true, false), rfl, fun h => by cases h⟩

end BihLaw.Findings.Bih4313CrossCheck
