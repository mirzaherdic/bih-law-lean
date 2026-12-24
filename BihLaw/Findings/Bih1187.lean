import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1187: governing board of a municipal kindergarten in Zapadnohercegovački kanton: five to seven members, at least half appointed by the founder from its own ranks and the parents, the composition left to the founding act (Zakon o predškolskom odgoju i naobrazbi čl. 31 st. 2, 3, 5) vs parity of the founder, the parents' council and the professional staff (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36 st. 2)

Formalized in MH-942, with the framework reading of BIH-0261 (certified) and in the shape of BIH-1144.

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by position),
čl. 31:
* st. 2: 'Upravno vijeće ima od 5 do 7 članova'
* st. 3: 'Najmanje polovicu članova upravnog vijeća imenuje osnivač iz vlastitih redova i redova roditelja djece korisnika
  usluga, a ostali članovi upravnog vijeća biraju se tajnim glasovanjem iz reda odgojitelja i stručnih suradnika dječjeg
  vrtića.'
* st. 5: 'Sastav i broj članova upravnog vijeća, način izbora, odnosno imenovanja njegovih članova, način rada i donošenja
  odluka utvrđuje se aktom o osnivanju i statutom dječjeg vrtića.'
čl. 35: the rules on the manner of choosing the board do not apply to a kindergarten founded by a domestic person.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 36 st. 1: 'Organ
upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog odbora biraju se na osnovu javnog
konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja predškolske ustanove u skladu s
procedurom koja se utvrđuje propisima i aktima …' čl. 3 and čl. 51 bind the cantons.

Modelling choices.
* Situation: a kindergarten whose founding act fixes the board; `municipal` where a municipality alone founded it (the public
  institution of the framework). Conduct: the board's composition.
* **A choice, not only an outer limit.** St. 2 gives a range, st. 3 a minimum ('najmanje polovicu') and st. 5 hands 'sastav i
  broj' (the composition and the number) to the founding act and the statute: the law gives the founder the choice of the
  composition itself. If čl. 31 is read as a mere outer limit within which the framework law decides, nothing collides
  (`limit_no_collision`: a board of six, two from each group, meets both).
* St. 3 is encoded on its narrowest reading: at least one member from the founder's own ranks, at least one parent, at least
  one member of the staff. Fewer boards are then allowed; the witness's is one of them.
* 'paritetna zastupljenost' is the same number of members from each group, as in BIH-0261 with its sources. The finding does
  not depend on it: `conflict_loose` proves it also where parity asks only that no group is more than one member ahead of
  another (the reading of 'ravnopravna' in BIH-0343).
* The parents' members are counted as the share of the 'vijeće roditelja', although čl. 31 has the founder pick them: that
  favours compatibility.
* 'stručno osoblje' is the educators and the associates together (`staff`).
* Not claimed: the procedure (public competition for every member).
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1187

/-- A kindergarten of the canton whose founding act fixes the board. -/
structure Kindergarten where
  /-- Founded by a municipality (čl. 6 st. 1 item 1), so a public institution; otherwise by a domestic person. -/
  municipal : Bool
  deriving Repr

/-- The board: members by group. -/
structure Board where
  /-- From the founder's own ranks ('iz vlastitih redova'). -/
  founder : Nat
  /-- 'iz … redova roditelja djece korisnika usluga' -/
  parents : Nat
  /-- 'iz reda odgojitelja i stručnih suradnika' -/
  staff : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff

/-- The boards čl. 31 st. 2 and 3 admit: five to seven members, the founder's appointees (its own and the parents) at least
half. -/
def Board.cantonal (b : Board) : Prop :=
  (5 ≤ b.size ∧ b.size ≤ 7) ∧ b.size ≤ 2 * (b.founder + b.parents) ∧ 1 ≤ b.founder ∧ 1 ≤ b.parents ∧ 1 ≤ b.staff

/-- Equal numbers from the three groups. -/
def Board.parity (b : Board) : Prop := b.founder = b.parents ∧ b.parents = b.staff

/-- The looser reading: no group more than one member ahead of another. -/
def Board.balanced (b : Board) : Prop :=
  b.founder ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1 ∧
  b.parents ≤ b.staff + 1 ∧ b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98",
    article := article }

/-- Canton čl. 35: the rules on the manner of choosing the board 'ne primjenjuju se na dječji vrtić koji je osnivala domaća
pravna ili fizička osoba'. -/
def cantonPrivate : Exception Kindergarten :=
  { source := cantonSource "čl. 35"
    holds := fun k => k.municipal = false }

/-- Canton čl. 31 st. 2, 3 and 5. Conditions encoded: a kindergarten; exception čl. 35. Allowed: every board of five to seven
with at least half from the founder and the parents and the rest from the staff, in the composition the founding act sets. -/
def cantonBoard : Norm Kindergarten Board :=
  { source := cantonSource "čl. 31 st. 2, 3, 5"
    scope := fun _ => True
    exceptions := [cantonPrivate]
    deontic := .permission fun _ b => b.cantonal }

/-- Framework čl. 36 st. 2. Conditions encoded: a public institution (st. 1). Compliant: parity of the three groups. -/
def frameworkBoard : Norm Kindergarten Board :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07", article := "čl. 36 st. 2" }
    scope := fun k => k.municipal = true
    deontic := .duty fun _ b => b.parity }

/-- Witness: in 2026 a municipality of the canton adopts the founding act of its kindergarten. -/
def witness : Kindergarten := { municipal := true }

/-- The board the founding act sets: seven members, four of the municipality, one parent, two educators. -/
def boardOfSeven : Board := { founder := 4, parents := 1, staff := 2 }

theorem canton_applies : cantonBoard.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [cantonBoard, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

theorem boardOfSeven_cantonal : boardOfSeven.cantonal := by
  simp [Board.cantonal, Board.size, boardOfSeven]

/-- The canton's law leaves the municipality this board; the framework law forbids it. -/
theorem conflict : GenuineConflict cantonBoard frameworkBoard :=
  ⟨witness, ⟨canton_applies, Norm.applies_of_no_exceptions rfl rfl,
    ⟨boardOfSeven, boardOfSeven_cantonal, fun h => absurd h.1 (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same where parity is read loosely: the municipality is three members ahead of the parents. -/
theorem conflict_loose :
    GenuineConflict cantonBoard { frameworkBoard with deontic := .duty fun _ b => b.balanced } :=
  ⟨witness, ⟨canton_applies, Norm.applies_of_no_exceptions rfl rfl,
    ⟨boardOfSeven, boardOfSeven_cantonal, fun h => absurd h.1 (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Of the sizes the canton allows, equal numbers are possible only with six. -/
theorem only_six (b : Board) (hc : b.cantonal) (hp : b.parity) : b.size = 6 := by
  obtain ⟨⟨h5, h7⟩, _⟩ := hc
  obtain ⟨h1, h2⟩ := hp
  unfold Board.size at *
  omega

/-- A board of six, two from each group, meets both. -/
theorem jointly_met : ∃ b : Board, b.cantonal ∧ b.parity :=
  ⟨{ founder := 2, parents := 2, staff := 2 }, by simp [Board.cantonal, Board.parity, Board.size]⟩

/-- The other reading of čl. 31, not taken: outer limits only, a duty beside the framework's. Nothing collides then. -/
theorem limit_no_collision (k : Kindergarten) :
    ¬ Collide { cantonBoard with deontic := .duty fun _ b => b.cantonal } frameworkBoard k := by
  intro ⟨_, _, h⟩
  obtain ⟨b, hb⟩ := jointly_met
  exact h b hb

/-- Control: a kindergarten founded by a domestic person falls outside both. -/
theorem no_collision_private : ¬ Collide cantonBoard frameworkBoard { municipal := false } :=
  fun h => Bool.noConfusion h.2.1.1

end BihLaw.Findings.Bih1187
