import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2645: one blind eye, the other at 0,6: 30 % (Lista invaliditeta 63/21, point 89) vs 40 % (table under point 90)

* Point 89: 'Gubitak vida na jednom oku, VO na tom oku manja od 0,05, a na drugom oku veća od 0,5 | 30%'.
* The table printed under point 90, 'Procjena oštećenja vidnih funkcija u odnosu na najbolje korigovanu vidnu oštrinu (VO ) na daljinu':
  a row for the better eye, a column for the worse one. Row 0,6-0,7, column 0,00: 40 %.

Read as printed, the conditions cross. The table has columns for 0,05, 0,02 and 0,00 only, so an eye at 0,03 falls under point 89 and under no cell;
and most cells lie outside point 89. Neither rule is the special one and no clause orders them (`conflict`).

Three other readings, each with its own result:
* every acuity belongs to some cell: then point 89 is one case inside the table and prevails (`settled_if_table_covers_all`);
* the one cell is compared with point 89: then the cell is the narrower rule and prevails (`settled_if_cell_alone`);
* the table serves only point 90, the damage of both eyes: then nothing collides (`no_collision_if_only_point_90`).

The List has no words that choose. Point 88 (an eye removed, 40 %) is another damage: no eye is removed here.
-/

namespace BihLaw.Findings.Bih2645

/-- A person with both eyes in place. Best corrected distance acuity ('VO') in hundredths: 60 is 0,6. -/
structure Sight where
  better : Nat
  worse : Nat
  deriving Repr, DecidableEq

def src (a : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Lista invaliditeta"
    gazette := "Službene novine Federacije BiH 63/21", article := a }

/-- The columns of the table: the worse eye. -/
def columns : List Nat := [50, 40, 30, 20, 10, 8, 5, 2, 0]

/-- The rows of the table as printed: the better eye from, to, and the percentages by column ('ø' is `none`). -/
def rows : List (Nat × Nat × List (Option Nat)) :=
  [ (80, 100, [none, some 10, some 10, some 10, some 20, some 20, some 20, some 20, some 30]),
    (60, 70,  [none, some 10, some 10, some 20, some 20, some 20, some 30, some 30, some 40]),
    (50, 50,  [some 10, some 10, some 10, some 20, some 20, some 30, some 30, some 40, some 50]),
    (40, 40,  [none, some 20, some 20, some 30, some 30, some 40, some 40, some 50, some 60]),
    (30, 30,  [none, none, some 30, some 30, some 40, some 40, some 50, some 60, some 70]),
    (20, 20,  [none, none, none, some 50, some 50, some 60, some 60, some 70, some 80]),
    (10, 10,  [none, none, none, none, some 70, some 70, some 80, some 80, some 90]),
    (8, 8,    [none, none, none, none, none, some 80, some 90, some 90, some 90]),
    (5, 5,    [none, none, none, none, none, none, some 90, some 90, some 90]),
    (2, 2,    [none, none, none, none, none, none, none, some 100, some 100]),
    (0, 0,    [none, none, none, none, none, none, none, some 100, some 100]) ]

/-- The percentage the table prints for the two acuities, if it has a cell for them. -/
def cell (s : Sight) : Option Nat :=
  match rows.find? (fun r => decide (r.1 ≤ s.better ∧ s.better ≤ r.2.1)) with
  | none => none
  | some r => ((columns.zip r.2.2).find? (fun c => c.1 == s.worse)).bind (·.2)

/-- Point 89 (quoted above). Conditions: the one eye under 0,05, the other over 0,5. The conduct is the percentage set for the sight. -/
def point89 : Norm Sight Nat :=
  { source := src "Prilog tač. 89"
    enacted := 20210910
    scope := fun s => s.worse < 5 ∧ 50 < s.better
    deontic := .duty fun _ pct => pct = 30 }

/-- The table under point 90. Condition: it has a cell for the two acuities. -/
def table : Norm Sight Nat :=
  { source := src "Prilog tač. 90 (tabela)"
    enacted := 20210910
    scope := fun s => (cell s).isSome = true
    deontic := .duty fun s pct => cell s = some pct }

/-- One eye sees nothing (0,00), the other 0,6 with correction. -/
def witness : Sight := { better := 60, worse := 0 }

theorem table_at_witness (c : Nat) (h : cell witness = some c) : c = 40 := by
  have e : cell witness = some 40 := by decide
  rw [e] at h
  exact (Option.some.inj h).symm

/-- A blind eye and another at 0,6: under 0,05 and over 0,5, so point 89 sets 30 %; the cell 0,6-0,7 / 0,00 of the table sets 40 %. An eye at 0,03
is under point 89 alone, two eyes at 0,4 and 0,05 under the table alone, so neither rule is special. -/
theorem conflict : GenuineConflict point89 table :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl (by decide : witness.worse < 5 ∧ 50 < witness.better),
    Norm.applies_of_no_exceptions rfl (by decide : (cell witness).isSome = true),
    fun c h => absurd ((show c = 30 from h.1).symm.trans (table_at_witness c h.2)) (by decide)⟩,
   unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { better := 60, worse := 3 })
      (by decide : (3 : Nat) < 5 ∧ 50 < (60 : Nat))
      (by decide : ¬ (cell { better := 60, worse := 3 }).isSome = true))
    (not_moreSpecific_of (t := { better := 40, worse := 5 })
      (by decide : (cell { better := 40, worse := 5 }).isSome = true)
      (by decide : ¬ ((5 : Nat) < 5 ∧ 50 < (40 : Nat))))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A second cell clashes too: the better eye at 0,8, the other at 0,02, is 20 % in the table. -/
theorem second_cell : Collide point89 table { better := 80, worse := 2 } := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by decide : (2 : Nat) < 5 ∧ 50 < (80 : Nat)),
    Norm.applies_of_no_exceptions rfl (by decide : (cell { better := 80, worse := 2 }).isSome = true), ?_⟩
  intro c ⟨h1, h2⟩
  have e : cell { better := 80, worse := 2 } = some 20 := by decide
  have h3 : cell { better := 80, worse := 2 } = some c := h2
  have h4 : c = 30 := h1
  rw [e] at h3
  have := Option.some.inj h3
  omega

/-- The table on another reading: it governs every pair of acuities, those between two columns going to one of the cells. -/
def tableForAll : Norm Sight Nat :=
  { table with
    scope := fun s => s.worse ≤ s.better
    deontic := .duty fun s pct => ∀ q, cell s = some q → pct = q }

/-- Control: then point 89 is the narrower rule and prevails (30 %). -/
theorem settled_if_table_covers_all : Settled point89 tableForAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s (h : s.worse < 5 ∧ 50 < s.better) => (by omega : s.worse ≤ s.better),
     { better := 40, worse := 40 }, Nat.le_refl 40, (by decide : ¬ ((40 : Nat) < 5 ∧ 50 < (40 : Nat)))⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The one cell of the table as a rule of its own. -/
def cellAlone : Norm Sight Nat :=
  { table with
    scope := fun s => s.worse = 0 ∧ 60 ≤ s.better ∧ s.better ≤ 70
    deontic := .duty fun _ pct => pct = 40 }

/-- Control: then the cell is the narrower rule and prevails (40 %). -/
theorem settled_if_cell_alone : Settled cellAlone point89 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s (h : s.worse = 0 ∧ 60 ≤ s.better ∧ s.better ≤ 70) => (by omega : s.worse < 5 ∧ 50 < s.better),
     { better := 80, worse := 0 }, (by decide : (0 : Nat) < 5 ∧ 50 < (80 : Nat)),
     (by decide : ¬ ((0 : Nat) = 0 ∧ 60 ≤ (80 : Nat) ∧ (80 : Nat) ≤ 70))⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The table as a part of point 90 alone: 'smanjenje VO na oba oka ispod 0,05'. -/
def tableOfPoint90 : Norm Sight Nat :=
  { table with scope := fun s => (cell s).isSome = true ∧ s.better < 5 }

/-- Control: then no one falls under both. -/
theorem no_collision_if_only_point_90 (s : Sight) : ¬ Collide point89 tableOfPoint90 s := by
  intro h
  have h1 : s.worse < 5 ∧ 50 < s.better := h.1.1
  have h2 : (cell s).isSome = true ∧ s.better < 5 := h.2.1.1
  omega

end BihLaw.Findings.Bih2645
