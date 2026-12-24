import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1144, cross-check (MH-1233)

Second formalization, written without reading `BihLaw.Findings.Bih1144` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1233 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-predskolskom-odgoju/` and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/`.

**The texts.**

* Canton, čl. 44 st. 2: "Upravno vijeće može imati od pet (5) do devet (9) članova." St. 3: "Najmanje dva (2) člana upravnog vijeća
  imenuje osnivač, a ostali članovi biraju se iz reda roditelja djece, odgojitelja i stručnih suradnika dječjeg vrtića." St. 5: "Omjer i
  broj članova upravnog vijeća, … bliže se uređuje aktom o osnivanju, statutom i drugim općim aktom dječjeg vrtića."
* Canton, čl. 50 st. 1: the provisions on "postupak imenovanja, trajanje mandata i razrješenje ravnatelja i članova upravnog vijeća ne
  primjenjuju se na dječji vrtić u privatnom vlasništvu".
* State, čl. 36 st. 1: the organ of management "u javnoj predškolskoj ustanovi" is the 'upravni odbor'. St. 2: "Članovi upravnog odbora
  biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske
  ustanove u skladu s procedurom koja se utvrđuje propisima i aktima koje donose nadležne obrazovne vlasti i predškolske ustanove."

**Readings.**

* 'Paritetna zastupljenost' of three groups is equal representation: as many members from each. The rules the canton and the institution
  make are for the procedure only, so the state norm does not yield on the composition.
* The canton leaves the ratio to the kindergarten's own acts (st. 5) within st. 2 and 3: at least two of the founder and the rest from
  parents and staff. Any such composition is allowed; that is the permission. St. 3 fixes no minimum for the parents or the staff; only
  boards with at least one of each are counted as allowed, which leaves out the compositions one could dispute.
* If 'po principu' were read loosely, as parity as near as the number of members lets it be (no two groups differ by more than one),
  the canton still allows boards that miss it. `conflict_loose` proves the collision on that reading too, so it does not depend
  on whether five members can 'in principle' be on a par.
-/

namespace BihLaw.Findings.Bih1144CrossCheck

open BihLaw

/-- The appointment of a kindergarten's governing board in the canton. -/
structure Situation where
  /-- the day, `YYYYMMDD` -/
  day : Nat
  /-- a public institution (canton čl. 2 st. 1, čl. 7 st. 1 to 3); otherwise 'u privatnom vlasništvu' (čl. 7 st. 4) -/
  isPublic : Bool
  deriving DecidableEq, Repr

/-- The board: members of the founder, from the parents, and from the educators and professional associates. -/
structure Conduct where
  founder : Nat
  parents : Nat
  staff : Nat
  deriving DecidableEq, Repr

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o predškolskom odgoju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

def privateKindergarten : Exception Situation where
  source := hnk "čl. 50 st. 1"
  holds s := s.isPublic = false

/-- Čl. 44 st. 2, 3 and 5, since 15. 8. 2000. Allows: five to nine members, at least two of them the founder's, the rest from parents and
staff. -/
def boardOfFiveToNine : Norm Situation Conduct where
  source := hnk "čl. 44 st. 2, 3, 5"
  enacted := 20000815
  scope s := 20000815 ≤ s.day
  exceptions := [privateKindergarten]
  deontic := .permission fun _ c =>
    5 ≤ c.founder + c.parents + c.staff ∧ c.founder + c.parents + c.staff ≤ 9 ∧
      2 ≤ c.founder ∧ 1 ≤ c.parents ∧ 1 ≤ c.staff

/-- Equal representation. -/
def Parity (c : Conduct) : Prop := c.founder = c.parents ∧ c.parents = c.staff

/-- The loose reading: no group has more than one member more than another. -/
def NearParity (c : Conduct) : Prop :=
  c.founder ≤ c.parents + 1 ∧ c.founder ≤ c.staff + 1 ∧ c.parents ≤ c.founder + 1 ∧
    c.parents ≤ c.staff + 1 ∧ c.staff ≤ c.founder + 1 ∧ c.staff ≤ c.parents + 1

/-- Čl. 36 st. 1 and 2, since 21. 11. 2007 (čl. 55). Condition: a public preschool institution. Duty: the board represents the three
groups on a par, in the sense of `parity`. -/
def boardOnAPar (parity : Conduct → Prop) : Norm Situation Conduct where
  source := okvirni "čl. 36 st. 2"
  enacted := 20071121
  scope s := 20071121 ≤ s.day ∧ s.isPublic = true
  deontic := .duty fun _ c => parity c

def witness : Situation := { day := 20261224, isPublic := true }

theorem permission_applies : boardOfFiveToNine.applies witness := by
  refine ⟨(by decide : 20000815 ≤ 20261224), ?_⟩
  intro e he
  simp only [boardOfFiveToNine, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  cases h

theorem genuine_of (parity : Conduct → Prop) (c : Conduct)
    (ha : 5 ≤ c.founder + c.parents + c.staff ∧ c.founder + c.parents + c.staff ≤ 9 ∧
      2 ≤ c.founder ∧ 1 ≤ c.parents ∧ 1 ≤ c.staff) (hn : ¬ parity c) :
    GenuineConflict boardOfFiveToNine (boardOnAPar parity) :=
  ⟨witness, ⟨permission_applies, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, c, ha, hn⟩,
    unsettled_of_order_ne (by simp [boardOfFiveToNine, boardOnAPar, hnk, okvirni]) (fun h => h) (fun h => h)⟩

/-- A public kindergarten's board has five members: two of the founder, two parents and one educator. The canton allows it; the state
law asks for as many members from each of the three. -/
theorem conflict : GenuineConflict boardOfFiveToNine (boardOnAPar Parity) :=
  genuine_of Parity ⟨2, 2, 1⟩ (by decide) (fun h => by cases h.2)

/-- On the loose reading: nine members, seven of them the founder's, one parent and one educator. -/
theorem conflict_loose : GenuineConflict boardOfFiveToNine (boardOnAPar NearParity) :=
  genuine_of NearParity ⟨7, 1, 1⟩ (by decide) (fun h => absurd h.1 (by decide))

/-- A board of five, seven or eight, sizes čl. 44 st. 2 allows, is never on a par; six and nine can be. -/
theorem no_parity {c : Conduct} (h : c.founder + c.parents + c.staff = 5 ∨ c.founder + c.parents + c.staff = 7 ∨
    c.founder + c.parents + c.staff = 8) : ¬ Parity c := by
  intro ⟨h₁, h₂⟩
  omega

/-- A private kindergarten is outside both. -/
theorem no_conflict_private (parity : Conduct → Prop) {s : Situation} (h : s.isPublic = false) :
    ¬ Collide boardOfFiveToNine (boardOnAPar parity) s :=
  not_collide_of_defeated_left ⟨privateKindergarten, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1144CrossCheck
