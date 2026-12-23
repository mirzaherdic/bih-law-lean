import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1144: governing board of a public kindergarten in Hercegovačko-neretvanski kanton: five to nine members, at least two from the founder, the ratio left to the founding act (Zakon o predškolskom odgoju čl. 44 st. 2, 3, 5) vs parity of the founder, the parents' council and the professional staff (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36 st. 2)

Formalized in MH-929, with the framework reading of BIH-0261 (certified).

Zakon o predškolskom odgoju (Narodne novine Hercegovačko-neretvanske županije 5/00), čl. 44:
* st. 2: 'Upravno vijeće može imati od pet (5) do devet (9) članova.'
* st. 3: 'Najmanje dva (2) člana upravnog vijeća imenuje osnivač, a ostali članovi biraju se iz reda roditelja djece,
  odgojitelja i stručnih suradnika dječjeg vrtića.'
* st. 5: 'Omjer i broj članova upravnog vijeća, postupak izbora i imenovanja, način rada i donošenja pravno valjanih odluka
  bliže se uređuje aktom o osnivanju, statutom i drugim općim aktom dječjeg vrtića.'

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1: 'Organ
upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na osnovu javnog
konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske ustanove u skladu s
procedurom koja se utvrđuje propisima i aktima …' čl. 3 and čl. 51 bind the cantons.

Modelling choices.
* Situation: a kindergarten whose founding act fixes the board. Conduct: the board's composition.
* **A choice, not only an outer limit.** St. 2 says 'može imati', st. 3 'najmanje dva', and st. 5 hands 'omjer i broj' (the
  ratio and the number) to the founding act and the statute. The founder is therefore given the choice of the ratio itself, in
  more words than in BIH-0672, whose act has only a range. If čl. 44 is read as a mere outer limit within which the framework
  law decides, nothing collides (`limit_no_collision`: a board of six, two from each group, meets both).
* St. 3 is encoded on its narrowest reading: at least one parent, one educator and one associate among 'ostali članovi'.
  Fewer boards are then allowed; the witness is one of them.
* 'paritetna zastupljenost' is the same number of members from each group, as in BIH-0261 with its sources. The finding does
  not depend on it: `conflict_loose` proves it also where parity asks only that no group is more than one member ahead of
  another (the reading of 'ravnopravna' in BIH-0343).
* 'stručno osoblje' is the educators and the associates together. The founder's appointees represent the founder.
* Private kindergartens: the framework article speaks of public institutions only; both norms are limited to those.
* Not claimed: the procedure (public competition for every member).
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1144

/-- A kindergarten of the canton whose founding act fixes the board. -/
structure Kindergarten where
  /-- 'javna ustanova' (canton čl. 2 st. 1; framework čl. 36 st. 1). -/
  isPublic : Bool
  deriving Repr

/-- The board: members by group. -/
structure Board where
  founder : Nat
  parents : Nat
  educators : Nat
  associates : Nat
  deriving Repr

def Board.staff (b : Board) : Nat := b.educators + b.associates

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff

/-- The boards čl. 44 st. 2 and 3 admit. -/
def Board.cantonal (b : Board) : Prop :=
  (5 ≤ b.size ∧ b.size ≤ 9) ∧ 2 ≤ b.founder ∧ 1 ≤ b.parents ∧ 1 ≤ b.educators ∧ 1 ≤ b.associates

/-- Equal numbers from the three groups. -/
def Board.parity (b : Board) : Prop := b.founder = b.parents ∧ b.parents = b.staff

/-- The looser reading: no group more than one member ahead of another. -/
def Board.balanced (b : Board) : Prop :=
  b.founder ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1 ∧
  b.parents ≤ b.staff + 1 ∧ b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1

/-- čl. 44 st. 2, 3 and 5. Conditions encoded: a public kindergarten. Allowed: every board of five to nine with at least two
founder's members and the rest from parents, educators and associates, in the ratio the founding act sets. -/
def cantonBoard : Norm Kindergarten Board :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o predškolskom odgoju",
        gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00",
        article := "čl. 44 st. 2, 3, 5" }
    scope := fun k => k.isPublic = true
    deontic := .permission fun _ b => b.cantonal }

/-- Framework čl. 36 st. 2. Conditions encoded: a public institution (st. 1). Compliant: parity of the three groups. -/
def frameworkBoard : Norm Kindergarten Board :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07", article := "čl. 36 st. 2" }
    scope := fun k => k.isPublic = true
    deontic := .duty fun _ b => b.parity }

/-- Witness: in 2026 a municipality adopts the founding act of its public kindergarten. -/
def witness : Kindergarten := { isPublic := true }

/-- The board the founding act sets: seven members, four of the founder, one parent, one educator, one associate. -/
def boardOfSeven : Board := { founder := 4, parents := 1, educators := 1, associates := 1 }

theorem boardOfSeven_cantonal : boardOfSeven.cantonal := by
  simp [Board.cantonal, Board.size, Board.staff, boardOfSeven]

/-- The canton's law leaves the municipality this board; the framework law forbids it. -/
theorem conflict : GenuineConflict cantonBoard frameworkBoard :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨boardOfSeven, boardOfSeven_cantonal, fun h => absurd h.1 (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same where parity is read loosely: the founder is three members ahead of the parents. -/
theorem conflict_loose :
    GenuineConflict cantonBoard { frameworkBoard with deontic := .duty fun _ b => b.balanced } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨boardOfSeven, boardOfSeven_cantonal, fun h => absurd h.1 (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Of the sizes the canton allows, equal numbers are possible only with six or nine. -/
theorem six_or_nine (b : Board) (hc : b.cantonal) (hp : b.parity) : b.size = 6 ∨ b.size = 9 := by
  obtain ⟨⟨h5, h9⟩, _⟩ := hc
  obtain ⟨h1, h2⟩ := hp
  unfold Board.size at *
  omega

/-- A board of six, two from each group, meets both. -/
theorem jointly_met : ∃ b : Board, b.cantonal ∧ b.parity :=
  ⟨{ founder := 2, parents := 2, educators := 1, associates := 1 }, by
    simp [Board.cantonal, Board.parity, Board.size, Board.staff]⟩

/-- The other reading of čl. 44, not taken: outer limits only, a duty beside the framework's. Nothing collides then. -/
theorem limit_no_collision (k : Kindergarten) :
    ¬ Collide { cantonBoard with deontic := .duty fun _ b => b.cantonal } frameworkBoard k := by
  intro ⟨_, _, h⟩
  obtain ⟨b, hb⟩ := jointly_met
  exact h b hb

/-- Control: a private kindergarten falls outside. -/
theorem no_collision_private : ¬ Collide cantonBoard frameworkBoard { isPublic := false } :=
  fun h => Bool.noConfusion h.1.1

end BihLaw.Findings.Bih1144
