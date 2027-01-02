import BihLaw.Defeasible

/-!
# BIH-4410, cross-check (MH-3953)

Second formalization, written without reading `BihLaw.Findings.Bih4410` or the finding's explanation (`docs/method/cross-check.md`).

* KS law on social protection čl. 136 st. 3: "Iznos dodatka na djecu … utvrđuje Kantonalno ministarstvo i ne može biti manji od 7 % prosječne
  plaće." St. 4: "Iznos dodatka na djecu, za djecu, odnosno porodicu iz stava 1. ovog člana se uvećava za 50% iznosa dodatka na djecu za svako
  dijete." St. 5: the same for "iz stava 2." and "10% iznosa dodatka na djecu". St. 1: a child without a parent, or a family with one of the listed
  grounds (disability, illness, permanent allowance); st. 2: a family with three or more children. Both "bez obzira na prihode".
* Instruction 20/26 čl. 4 st. 1: a) "Iznos dodatka na djecu (7% …) 56,00 KM"; b) "Iznos uvećanog dodatka" (st. 4) 84,00; c) (st. 5) 61,60;
  d) "Iznos uvećanog dodatka na djecu (član 136. st. (4) i (5) Zakona) 92,40 KM".

The law names the base of both increases, "iznosa dodatka na djecu", with the words st. 3 uses for the amount the Ministry sets; the instruction
keeps those words for the 56 KM and calls the others "uvećani". So each increase is a share of 56 KM. Amounts in fening a month for each child.
-/

namespace BihLaw.Findings.Bih4410CrossCheck

open BihLaw

structure Case where
  /-- a child up to 18 (or čl. 137 st. 2, 3) in a family that meets čl. 132 -/
  eligible : Bool
  /-- a ground of čl. 136 st. 1 -/
  ground : Bool
  /-- three or more children, st. 2 -/
  threeChildren : Bool

/-- čl. 4 st. 1 a) of the instruction, under čl. 136 st. 3: 7 % of 800 KM. -/
def base : Nat := 5600

def share (holds : Bool) (percent : Nat) : Nat := if holds then base * percent / 100 else 0

/-- čl. 4 st. 1 d): both grounds. -/
def instruction : Norm Case Nat :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
                gazette := "Službene novine Kantona Sarajevo 20/26", article := "čl. 4 st. 1 tač. d" },
    enacted := 20260522,
    scope := fun s => s.eligible = true ∧ s.ground = true ∧ s.threeChildren = true,
    deontic := .duty fun _ amount => amount = 9240 }

/-- čl. 136 st. 4 and 5: the increase of each ground that is met. -/
def law : Norm Case Nat :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law,
                act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
                gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
                article := "čl. 136 st. 4, 5" },
    enacted := 20221007,
    scope := fun s => s.eligible = true ∧ (s.ground = true ∨ s.threeChildren = true),
    deontic := .duty fun s amount => amount = base + share s.ground 50 + share s.threeChildren 10 }

/-- A family with three children, one of them with coeliac disease. -/
def witness : Case := ⟨true, true, true⟩

theorem law_amount : base + share true 50 + share true 10 = 8960 := by decide

theorem collide : Collide instruction law witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = 9240 := h1
  have h2' : c = 8960 := h2
  omega

/-- 92.40 KM by the instruction, 89.60 KM by the law. A bylaw against its law, neither gives way: genuine. -/
theorem conflict : GenuineConflict instruction law :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Items b) and c), for one ground alone, are what the law gives. -/
theorem items_b_c_agree : base + share true 50 + share false 10 = 8400 ∧ base + share false 50 + share true 10 = 6160 := by decide

/-- No base the Ministry could have set under st. 3 gives both item b) and item d) by the law's two increases. -/
theorem no_base_fits (b : Nat) (hb : 100 * b + 50 * b = 840000) : 100 * b + 50 * b + 10 * b ≠ 924000 := by omega

/-- The reading not taken: the increase of st. 5 is a share of the amount already raised by st. 4 (the order makes no difference). -/
def lawCompounded : Norm Case Nat :=
  { law with deontic := .duty fun s amount =>
      amount = (base + share s.ground 50) + (if s.threeChildren then (base + share s.ground 50) * 10 / 100 else 0) }

theorem no_conflict_if_compounded : ¬ GenuineConflict instruction lawCompounded := by
  intro ⟨s, ⟨ha, _, hc⟩, _⟩
  have hg : s.ground = true := ha.1.2.1
  have ht : s.threeChildren = true := ha.1.2.2
  apply hc 9240
  refine ⟨rfl, ?_⟩
  show 9240 = (base + share s.ground 50) + (if s.threeChildren then (base + share s.ground 50) * 10 / 100 else 0)
  rw [hg, ht]
  decide

end BihLaw.Findings.Bih4410CrossCheck
