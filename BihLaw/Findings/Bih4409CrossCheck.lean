import BihLaw.Defeasible

/-!
# BIH-4409, cross-check (MH-3953)

Second formalization, written without reading `BihLaw.Findings.Bih4409` or the finding's explanation (`docs/method/cross-check.md`).

* Instruction 20/26 čl. 2 st. 1 c): "Iznos stalne novčane pomoći za jednog člana domaćinstva iznosi 240,00 KM, a za svakog narednog člana
  domaćinstva se uvećava za 48,00 KM." Item a) gives the same figures as the amount sufficient for support (law čl. 18 st. 1).
* KS law on social protection čl. 19 st. 1: "Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini razlike ukupnih prihoda članova
  domaćinstva i iznosa najnižeg primanja domaćinstva koji se smatra dovoljnim za izdržavanje u smislu člana 18." (FBiH law čl. 25: the same.)
  Čl. 13 st. 3 has the minister set "visine novčanih davanja po osnovu prava iz ovog zakona": no power to leave the law's measure.

The situations are those of a household without a member who has an allowance for care (law čl. 18 st. 2, 19 st. 2; instruction items b and d).
Amounts in fening a month.
-/

namespace BihLaw.Findings.Bih4409CrossCheck

open BihLaw

structure Case where
  furtherMembers : Nat
  /-- meets the conditions of federal čl. 22 and 23 and cantonal čl. 6, 7, 21 and 22 other than the income -/
  eligible : Bool
  /-- all income of the members (čl. 9, 12) -/
  income : Nat

def sufficient (s : Case) : Nat := 24000 + 4800 * s.furtherMembers

/-- Entitled: not enough income (federal čl. 22 st. 1 tač. 2). -/
def Entitled (s : Case) : Prop := s.eligible = true ∧ s.income < sufficient s

/-- čl. 2 st. 1 c) of the instruction. -/
def instruction : Norm Case Nat :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
                gazette := "Službene novine Kantona Sarajevo 20/26", article := "čl. 2 st. 1 tač. c" },
    enacted := 20260522,
    scope := Entitled,
    deontic := .duty fun s award => award = 24000 + 4800 * s.furtherMembers }

/-- čl. 19 st. 1 of the law. -/
def law : Norm Case Nat :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law,
                act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
                gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
                article := "čl. 19 st. 1" },
    scope := Entitled,
    deontic := .duty fun s award => award = sufficient s - s.income }

/-- They collide for every entitled household with some income. -/
theorem collide (s : Case) (h : Entitled s) (hi : 0 < s.income) : Collide instruction law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = sufficient s := h1
  have h2' : c = sufficient s - s.income := h2
  have h3 := h.2
  omega

/-- Lives alone, income 100 KM. -/
def witness : Case := ⟨0, true, 10000⟩

theorem witness_amount : sufficient witness - witness.income = 14000 := by decide

/-- 240 KM by the instruction, 140 KM by the law. A bylaw against its law, neither gives way: genuine. -/
theorem conflict : GenuineConflict instruction law :=
  ⟨witness, collide witness ⟨rfl, by decide⟩ (by decide), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Without income the two give the same. -/
theorem no_collision_without_income (s : Case) (h : s.income = 0) : ¬ Collide instruction law s := by
  intro ⟨_, _, hc⟩
  apply hc (sufficient s)
  refine ⟨rfl, ?_⟩
  show sufficient s = sufficient s - s.income
  rw [h, Nat.sub_zero]

/-- Item c) read as the highest amount (the reading not taken: "iznosi", where st. 3 of the same article writes "do visine"). -/
def instructionAsMaximum : Norm Case Nat :=
  { instruction with deontic := .duty fun s award => award ≤ 24000 + 4800 * s.furtherMembers }

theorem no_conflict_if_maximum : ¬ GenuineConflict instructionAsMaximum law := by
  intro ⟨s, ⟨_, _, hc⟩, _⟩
  exact hc (sufficient s - s.income) ⟨Nat.sub_le _ _, rfl⟩

end BihLaw.Findings.Bih4409CrossCheck
